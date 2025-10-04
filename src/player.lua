Player = {}
Player.__index = Player

function Player:new()
    print("created")
    local obj = {
        ghost = false,
        sprite = 0,
        posX = 64,
        posY = 64,
        maxSpeed = 3,
        speedX = 0,
        speedY = 0,
        accel =0.5,
    }
    setmetatable(obj, Player)
    return obj
end

function Player:update()
    
end

function Player:draw()
    spr(self.sprite, self.posX, self.posY)
end

function Player:movement()
    -- Left / A
    if btn(0) and self.speedX > -self.maxSpeed then
        self.speedX = self.speedX - self.accel
    end

    -- Right / D
    if btn(1) and self.speedX < self.maxSpeed then
        self.speedX = self.speedX + self.accel
    end

    if not btn(0) and self.speedX < 0 then
        self.speedX = self.speedX + self.accel
    end

    if not btn(1) and self.speedX > 0 then
        self.speedX = self.speedX - self.accel
    end

    self.posX = ceil(self.posX + self.speedX)
end
