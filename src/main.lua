
function _init()
    spriteAnim = SpriteAnim:new({
        frames = {2, 3, 4, 5, 6, 7, 8},
        speed = 0.2,
        loop = true,
        width = 2;
        height = 2,

    })
    spriteAnim:play()
    player = Player:new(spriteAnim)
end

-- update runs every frame
function _update()
    player:update()
    player:movement()
end

-- draw runs every frame
function _draw()
    cls()
    camera(0,0)
    map(0, 0, 0, 0, 128, 128)
    player:draw()
end