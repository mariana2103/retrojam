
function _init()
    -- spriteAnim = SpriteAnim:new({
    --     frames = {2, 3, 4, 5, 6, 7, 8},
    --     speed = 0.2,
    --     loop = true,
    --     width = 2;
    --     height = 2,
    -- })
    -- spriteAnim:play()
    level = 1;

    player = Ghost:new({
        posX = 10,
        posY = 80
    })

    zombie = Zombie:new({
        posX = 15,
        posY = 88.4
    })

    button = Button:new({
        posX = 50,
        posY = 60,
        portalX = 10,
        portalBeginY = 12,
        column_size = 12
    })
    music(0, 1)

    --starfield_demo(10, 80, 60, 13,1 ,7)
end

function print_table(tbl, indent)
    indent = indent or 0
    for k, v in pairs(tbl) do
        local prefix = tostr(k) .. ": "
        if type(v) == "table" then
            --print(prefix) -- printh prints to the log
            --print_table(v, indent + 1)
        else
            --print(prefix .. tostr(v))
        end
    end
end

-- update runs every frame
function _update()
    
    player:update()
    zombie:update()
    player:IsNearHuman({{x=zombie.posX, y=zombie.posY}}, {zombie})
    zombie:IsNearButton({{x=button.posX, y= button.posY}}, {button})

    if btn(4) then 
        run()
    end
    update_psystems()
end

-- draw runs every frame
function _draw()
    cls()
    camera(0,0)
    map(0, 0, 0, 0, 128, 128)
    -- print(player.currAnimString)
    -- print_table(player)
    -- print_table(idle, 2) -- these tables exist -- working
    -- print_table(dead, 2)
    -- print(tostr(getmetatable(idle)))
    -- print(player.animSprites.currAnimSprite) -- nil
    
    button:draw()
    player:draw()
    zombie:draw()

    for ps in all(particle_systems) do
        draw_ps(ps)
    end

    -- print(tostring(player.activating))
    -- print(tostring(player:collideY()))
    -- player.animSprites.currAnimSprite.play()

    -- print("Player can jump: " .. tostring(player:canJump()))
    -- print("XSpeed: " .. tostring(player.speedX))
    -- print("ColY: " .. tostring(player:collideY()))
    -- print("SpeedY: " .. tostring(player.speedY))
    -- print("Buttonup: " .. tostring(btnp(2)))

    -- this code has to be in the end
    if player.interact then
        text = "press x to interact"
        rectfill(0, 0, #text * 4, 6, 1) -- 1 is bg_color = 
        print(text, 1, 1, 7)
        --print(player.interactable)
    end

    --print(player.interact)

    restartText = "press z to restart"
    rectfill(-1, 121, #restartText * 4, 128, 1)
    print(restartText, 1, 122, 7)

    --print(player.interactable)
    --print(zombie.playing)

end

-- #include users/miguelsouto/documents/retrojam/src/anim_sprite.lua
-- #include users/miguelsouto/documents/retrojam/src/player.lua
-- #include users/miguelsouto/documents/retrojam/src/zombie.lua
-- #include users/miguelsouto/documents/retrojam/src/main.lua