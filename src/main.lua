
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
    player:draw()
    print(player.speedX)
    print(btnp(0))
end