-- MAME autoboot script: screenshots of the running BIOS, optional test mode and joystick taps.
-- Environment: MODE=boot|dip|test (dip: "Setting Mode" DIP on, test: hold the test button),
--   LAST=<last frame>, STEP=<frames between shots>, or SHOTS=<f1,f2,...> for shots at those frames only;
--   KEYS, DIPS, MEMCARD as in mame_inputs.lua.
-- Use a fresh -cfg_directory per run: MAME saves DIP settings in its cfg files.
local mode = os.getenv("MODE") or "boot"
local last = tonumber(os.getenv("LAST") or "1800")
local step = tonumber(os.getenv("STEP") or "30")
local shots = nil
if os.getenv("SHOTS") then
  shots = {}
  for v in os.getenv("SHOTS"):gmatch("%d+") do shots[tonumber(v)] = true end
end
local dsw = manager.machine.ioport.ports[":DSW"].fields["Setting Mode"]
local test = manager.machine.ioport.ports[":TEST"].fields["Service Mode"]
local function field(name)   -- find an input by name in any port
  for _, port in pairs(manager.machine.ioport.ports) do
    if port.fields[name] then return port.fields[name] end
  end
end
-- DEBUG_CMDS (needs -debug -debugger none): debugger commands separated by "||", e.g. a breakpoint faking a fault
local dbg = manager.machine.debugger
if dbg and os.getenv("DEBUG_CMDS") then
  for c in (os.getenv("DEBUG_CMDS") .. "||"):gmatch("(.-)||") do if c ~= "" then dbg:command(c) end end
  dbg:command("go")
end
-- JUMPS="41EE>1BE2@900" (needs -debug -debugger none): from frame 900 on, the first time that the program reaches $41EE it goes on at $1BE2
-- instead, once. For code that nothing calls: take over the start of a routine that is called again later. Several, separated by commas.
-- MAME does not let the debugger write the PC of this 68000 ("unknown symbol"), so a jmp is put in the ROM region and taken away at its first use.
if dbg and os.getenv("JUMPS") then
  local cpu, rom, todo = manager.machine.devices[":maincpu"], manager.machine.memory.regions[":cslot1:maincpu"], {}
  for a, b, f in os.getenv("JUMPS"):gmatch("(%x+)>(%x+)@?(%d*)") do todo[#todo + 1] = {from = tonumber(a, 16), to = tonumber(b, 16), at = tonumber(f) or 0} end
  JUMP_FRAME = emu.register_frame_done(function()
    local f = manager.machine.screens[":screen"]:frame_number()
    for _, j in ipairs(todo) do
      if not j.id and f >= j.at then
        j.old = {rom:read_u16(j.from), rom:read_u16(j.from + 2), rom:read_u16(j.from + 4)}
        for i, v in ipairs({0x4EF9, j.to >> 16, j.to & 0xFFFF}) do rom:write_u16(j.from + 2 * i - 2, v) end
        j.id = cpu.debug:bpset(j.to, "1", "")
      end
    end
  end)
  JUMP_STOP = emu.register_periodic(function()
    if dbg.execution_state ~= "stop" then return end
    local pc = cpu.state["CURPC"].value & 0xFFFFFF
    for _, j in ipairs(todo) do
      if j.id and not j.done and pc == j.to then
        cpu.debug:bpclear(j.id)
        j.done = true
        for i, v in ipairs(j.old) do rom:write_u16(j.from + 2 * i - 2, v) end
        print(string.format("jump $%06X > $%06X", j.from, j.to))
      end
    end
    dbg.execution_state = "run"
  end)
  dbg.execution_state = "run"
end
if os.getenv("ACTLOG") then dofile((debug.getinfo(1, "S").source:match("^@(.*[/\\])") or "") .. "mame_actions.lua") end
local inputs = dofile((debug.getinfo(1, "S").source:match("^@(.*[/\\])") or "") .. "mame_inputs.lua")
if os.getenv("BOT") then dofile((debug.getinfo(1, "S").source:match("^@(.*[/\\])") or "") .. "mame_bot.lua") end
emu.register_frame_done(function()
  local scr = manager.machine.screens[":screen"]
  local f = scr:frame_number()
  if mode == "dip" and f < 2 then dsw.user_value = 0 end
  if mode == "test" then test:set_value(f < 300 and 1 or 0) end
  inputs(f)
  if (shots and shots[f]) or (not shots and f % step == 0) then scr:snapshot(string.format("%s_%05d.png", mode, f)) end
  if f >= last then manager.machine:exit() end
end)
