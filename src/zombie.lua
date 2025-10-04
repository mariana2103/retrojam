Zombie = {}
Zombie.__index = Zombie

function Zombie:new(spriteAnim)
    local obj = {
        activr = false,
        sprite = spriteAnim,
        posX = 64,
        posY = 30,
        maxSpeedX = 3,
        maxSpeedY = 5,
        jumpSpeed = 5,
        speedX = 0,
        speedY = 0,
        accel = 0.5,
        gravity = 1,
        anims = {}
    }
    setmetatable(obj, Zombie)
    return obj
end

function Zombie:update()
    if not self.active then
        return
    end
    self.sprite:update()
    self:movement()
end

function Zombie:draw()
    self.sprite:draw(self.posX, self.posY)
end

function Zombie:movement()
    local x = self.posX
    local y = self.posY

    --HORIZONTAL MOVEMENT
    -- Left / A
    if btn(0) and self.speedX > -self.maxSpeedX then
        self.speedX = self.speedX - self.accel
        self.sprite.flipX = true
    end

    -- Right / D
    if btn(1) and self.speedX < self.maxSpeedX then
        self.speedX = self.speedX + self.accel
        self.sprite.flipX = false

    end

    if not btn(0) and self.speedX < 0 then
        self.speedX = self.speedX + self.accel
    end

    if not btn(1) and self.speedX > 0 then
        self.speedX = self.speedX - self.accel
    end

    self.posX = ceil(self.posX + self.speedX)

    if self:collideX() then
        self.posX = x
    end
    --------------

    -- VERTICAL MOVEMENT
    if btnp(2) and self:canJump() then
        self.speedY = -self.jumpSpeed
    end

    if self.speedY < self.maxSpeedY then
        self.speedY = self.speedY + self.gravity
    end

    self.posY = ceil(self.posY + self.speedY)

    if self:collideY() then
        self.speedY = 0
        self.posY = y
    end
    --------------

end

function Zombie:collideX()
    if fget(mget((self.posX + 2)/8, self.posY/8), 0) or
       fget(mget((self.posX + 14)/8, self.posY/8), 0) or
       fget(mget((self.posX + 2)/8, (self.posY + 15)/8 ), 0) or
       fget(mget((self.posX + 14)/8, (self.posY + 15)/8), 0) then
        return true
    end
    return false
end


function Zombie:collideY()
    if fget(mget((self.posX+4)/8, self.posY/8), 0)  or fget(mget((self.posX+4)/8, (self.posY+self.sprite.height*7 + 2)/8), 0) then
        return true
    end
    return false
end

function Zombie:canJump()
    if fget(mget((self.posX+(self.sprite.height/2)*8)/8, (self.posY+self.sprite.height*8+2)/8), 0) then
        return true
    end
    return false
end

