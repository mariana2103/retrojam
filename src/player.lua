Player = {}
Player.__index = Player

function Player:new(spriteAnim)
    local obj = {
        ghost = false,
        sprite = spriteAnim,
        posX = 64,
        posY = 40,
        maxSpeedX = 3,
        maxSpeedY = 5,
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
    self.sprite:update()
end

function Player:draw()
    self.sprite:draw(self.posX, self.posY)
end

function Player:movement()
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


function Player:collideX()
    local left = self.posX + 2
    local right = self.posX + self.sprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.sprite.height * 8- 1

    -- Verifica os 4 cantos horizontalmente
    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Player:collideY()
    local left = self.posX + 2
    local right = self.posX + self.sprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.sprite.height * 8 - 1

    -- Verifica os 4 cantos verticalmente
    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Player:canJump()
    local left = self.posX + 2
    local right = self.posX + self.sprite.width * 7
    local bottom = self.posY + self.sprite.height * 8

    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end
