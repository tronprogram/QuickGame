----------------------------------------------------
-- QuickGame text demo using unscii_qg_8x8.png
----------------------------------------------------
-- Colors
local bg = Color.create(16, 16, 32, 255)
local yellow = Color.create(255, 255, 0, 255)
local white = Color.create(255, 255, 255, 255)

Graphics.set_clear_color(bg)

----------------------------------------------------
-- FONT SETUP
----------------------------------------------------
-- Texture.load(path, flip, vram)
-- IMPORTANT: vram = 0 (false) here
local font_tex = Texture.load("unscii_qg_8x8.png", 0, 0)

-- Tilemap.create(atlasCols, atlasRows, texture, width, height)
-- Atlas is 16 columns by 12 rows. Allocate enough room for all glyphs we draw.
local font_map = Tilemap.create(16, 12, font_tex, 128, 16)

-- helper that writes glyphs into the tilemap
-- NOTE: Tilemap:draw_string() overwrites from index 0 every call, so we build
-- the tile data manually and then rebuild the mesh each frame.
local function write_text(tilemap, x, y, text, color, start_index)
    local idx = start_index
    for i = 1, #text do
        local ch = text:byte(i)
        local tx = x + (i - 1) * 8
        tilemap:set_tile(idx, tx, y, 8, 8, ch, color, 0)
        idx = idx + 1
    end
    return idx
end

----------------------------------------------------
-- STATE
----------------------------------------------------
local timer = Timer.create()
local msg_y = 96
local speed = 40
local show_help = true

----------------------------------------------------
-- UPDATE
----------------------------------------------------
local function update(dt)
    Input.update()

    -- move text with dpad
    if Input.button_held(PSP_UP) then
        msg_y = msg_y - speed * dt
    end
    if Input.button_held(PSP_DOWN) then
        msg_y = msg_y + speed * dt
    end

    -- toggle help
    if Input.button_pressed(PSP_SELECT) then
        show_help = not show_help
    end

    -- exit
    if Input.button_pressed(PSP_START) then
        QuickGame.request_exit()
    end
end

----------------------------------------------------
-- DRAW
----------------------------------------------------
local function draw()
    -- write all text into the tilemap, then rebuild before drawing
    local next_tile = 0
    next_tile = write_text(font_map, 32, 32, "QUICKGAME LUA TEXT DEMO", white, next_tile)
    next_tile = write_text(font_map, 32, 48, "UNSCII 8PX BITMAP FONT", white, next_tile)

    next_tile = write_text(font_map, 32, math.floor(msg_y), "HELLO FROM PSP \", white, next_tile)

    if show_help then
        next_tile = write_text(font_map, 32, 204, "DPAD: MOVE TEXT   SELECT: TOGGLE HELP", white, next_tile)
        next_tile = write_text(font_map, 32, 220, "START: EXIT", white, next_tile)
    end

    -- pad remaining tiles with transparent glyphs to avoid stale data
    for i = next_tile, (128 * 16) - 1 do
        font_map:set_tile(i, 0, 0, 0, 0, 0, 0, 0)
    end

    font_map:build()
    font_map:draw()

    -- little yellow square to prove primitives still work
    Primitive.draw_rectangle(24, 28, 8, 8, yellow, 0)
end

----------------------------------------------------
-- MAIN LOOP
----------------------------------------------------
while QuickGame.running() do
    local dt = timer:delta()
    update(dt)

    Graphics.start_frame()
    Graphics.clear()

    draw()

    Graphics.end_frame(true)
end
