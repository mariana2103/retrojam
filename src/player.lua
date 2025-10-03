Player = {}
Player.__index = Player

function Player:new()
    local obj = {
        ghost = false,
        sprite = 1,
        posX = 64,
        posY = 64
    }
    setmetatable(obj, Player)
    return obj
end

function Player:draw()
    spr(self.sprite, self.posX, self.posY)
end