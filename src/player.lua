Player = {}
Player.__index = Player

function Player:new()
    local obj = {
        ghost = false,
        sprite = 0,
        posX = 64,
        posY = 64,
        maxSpeed = 3,
        jumpSpeed = 5,
        speedX = 0,
        speedY = 0,
        accel = 0.5,
        gravity = 1,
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
    local x = self.posX
    local y = self.posY

    --SIDEWAYS MOVEMENT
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

    if self:collide() then
        self.posX = x
    end
    --------------

    -- GRAVITY
    if btnp(2) then
        self.speedY = -self.jumpSpeed
    end

    self.speedY = self.speedY + self.gravity
    self.posY = ceil(self.posY + self.speedY)
    if self:collide() then
        self.posY = y
    end
    --------------

end


function Player:collide()
    if fget(mget(self.posX/8, self.posY/8), 0) then
        return true
    end
    return false
end