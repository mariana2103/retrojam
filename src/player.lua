Player = {}
Player.__index = Player

function Player:new(config)
    local obj = {
        animSprites = config.animSprites or {},
        currAnimSprite = config.animSprites.idle or nil;
        posX = config.posX or 64,
        posY = config.posY or 40,
        maxSpeedX = config.maxSpeedX or 3,
        maxSpeedY = config.maxSpeedY or 5,
        jumpSpeed = config.jumpSpeed or 5,
        speedX = 0,
        speedY = 0,
        accel = config.accel or 0.5,
        gravity = config.gravity or 1,
        revive = false, -- bool revive will tell when the ghost should revive into zombie
    }
    setmetatable(obj, Player)
    return obj
end

function Player:update()
    self:movement()
    if self.currAnimSprite then
        self.currAnimSprite:update()
    end
end

function Player:draw()
    if self.currAnimSprite then
        self.currAnimSprite:draw(self.posX, self.posY)
    end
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
    local bottom = self.posY + self.sprite.height * 8 - 1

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

function Player:isOnFloor()
    return self:canJump()
end

function Player:animationState()
    if not self:inOnFloor() then
        self.currAnimSprite = self.animSprites.jump
    elseif self.speedX == 0 and self.speedY == 0 then
        self.currAnimSprite = self.animSprites.idle
    elseif self.speedX ~= 0 then
        self.currAnimSprite = self.animSprites.run
    elseif self.revive then 
         self.currAnimSprite = self.animSprites.revive
    end
end

function Player:activateRevive()
    self.revive = true
end