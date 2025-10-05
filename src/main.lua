
function _init()
    -- spriteAnim = SpriteAnim:new({
    --     frames = {2, 3, 4, 5, 6, 7, 8},
    --     speed = 0.2,
    --     loop = true,
    --     width = 2;
    --     height = 2,
    -- })
    -- spriteAnim:play()
    idle = SpriteAnim:new({frames = {64, 66}, speed = 0.07, loop = true, width = 2, height = 2})
    run = SpriteAnim:new({frames = {66,68}, speed = 0.2, loop = true, width = 2, height = 2})
    active = SpriteAnim:new({frames = {70, 72, 74, 76, 64}, speed = 0.1, loop = false, width = 2, height = 2})
    jump = SpriteAnim:new({frames = {78}, speed = 0.2, loop = false, width = 2, height = 2})
    dead = SpriteAnim:new({frames = {64, 64, 96, 96, 98, 98, 100, 102, 104}, speed = 0.1, loop = false, width = 2, height = 2})
    player = Zombie:new({animSprites={idle=idle, 
    run=run, 
    active=active,
    jump=jump, 
    dead=dead
    }})

end

function print_table(tbl, indent)
    indent = indent or 0
    for k, v in pairs(tbl) do
        local prefix = tostr(k) .. ": "
        if type(v) == "table" then
            print(prefix) -- printh prints to the log
            print_table(v, indent + 1)
        else
            print(prefix .. tostr(v))
        end
    end
end

-- update runs every frame
function _update()
    player:update()
end

-- draw runs every frame
function _draw()
    cls()
    camera(0,0)
    map(0, 0, 0, 0, 128, 128)
    -- print_table(idle, 2) -- these tables exist -- working
    -- print_table(dead, 2)
    -- print(tostr(getmetatable(idle)))
    -- print(player.animSprites.currAnimSprite) -- nil
    
    player:draw()
    -- player.animSprites.currAnimSprite.play()

    -- print("Player can jump: " .. tostring(player:canJump()))
    -- print("XSpeed: " .. tostring(player.speedX))
    -- print("ColY: " .. tostring(player:collideY()))
    -- print("SpeedY: " .. tostring(player.speedY))
    -- print("Buttonup: " .. tostring(btnp(2)))

    -- this code has to be in the end
    if player.interact then
        text = "press x to interact"
        rectfill(-1, -1, #text * 4, 6, 1) -- 1 is bg_color = 
        print(text, 1, 1, 7)
    end

    restartText = "press q to restart"
    rectfill(-1, 121, #restartText * 4, 128, 1)
    print(restartText, 1, 122, 7)

end

-- #include users/miguelsouto/documents/retrojam/src/anim_sprite.lua
-- #include users/miguelsouto/documents/retrojam/src/player.lua
-- #include users/miguelsouto/documents/retrojam/src/zombie.lua
-- #include users/miguelsouto/documents/retrojam/src/main.lua