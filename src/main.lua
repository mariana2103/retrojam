
function _init()
    player = Player:new()
end

-- update runs every frame
function _update()
    player:movement()
end

-- draw runs every frame
function _draw()
    cls()
    camera(0,0)
    map(0, 0, 0, 0, 128, 128)
    player:draw()
end