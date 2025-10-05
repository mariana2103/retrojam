Ghost = {}
Ghost.__index = Ghost

function Ghost:new(config)
    local obj = {
        animSprites = config.animSprites or {},
        currAnimSprite = config.animSprites.idle or nil,
        posX = config.posX or 63,
        posY = config.posY or 30,
        maxSpeedX = config.maxSpeedX or 2,
        maxSpeedY = config.maxSpeedY or 5,
        jumpSpeed = config.jumpSpeed or 5,
        speedX = 0,
        speedY = 0,
        accel = config.accel or 0.5,
        gravity = config.gravity or 1,
        revive = false, -- bool revive will tell when the ghost should revive into zombie
        dead = true,
        interact = false,
    }
    setmetatable(obj, Ghost)
    return obj
end

function Ghost:update()
    self:movement()
    if self.currAnimSprite then
        self.currAnimSprite:update()
    end
end

function Ghost:draw()
    if self.currAnimSprite then
        self.currAnimSprite:draw(flr(self.posX + 0.5), flr(self.posY + 0.5))
        -- self.currAnimSprite:draw(self.posX, self.posY)
    end
end

function Ghost:movement()
    local x = self.posX
    local y = self.posY

    -- HORIZONTAL MOVEMENT
    -- Left / A
    if btn(0) and self.speedX > -self.maxSpeedX then
        self.speedX = self.speedX - self.accel
        self.currAnimSprite.flipX = true
    end

    -- Right / D
    if btn(1) and self.speedX < self.maxSpeedX then
        self.speedX = self.speedX + self.accel
        self.currAnimSprite.flipX = false
    end

    if not btn(0) and self.speedX < 0 then
        self.speedX = self.speedX + self.accel
    end

    if not btn(1) and self.speedX > 0 then
        self.speedX = self.speedX - self.accel
    end

    -- -- if self.speedX > 0 then
    -- --     self.posX = ceil(self.posX + self.speedX)
    -- -- else 
    -- --     self.posX = flr(self.posX + self.speedX)
    -- -- end

    -- -- este ceil nao permite velocidade muito pequenas 
    -- -- acho melhor arrendondar depois e usar posX como float
    -- -- self.posX = ceil(self.posX + self.speedX)
    self.posX = self.posX + self.speedX

    if self:collideX() then
        self.posX = x
    end

    --------

    -- VERTICAL MOVEMENT

    if self.speedY < self.maxSpeedY then
        self.speedY = self.speedY + self.gravity
    end

    -- self.posY = ceil(self.posY + self.speedY)
    self.posY = self.posY + self.speedY

    -- -- if self.speedY > 0 then
    -- --     self.posY = ceil(self.posY + self.speedY)
    -- -- else 
    -- --     self.posY = flr(self.posY + self.speedY)
    -- -- end

    -- if self:collideY() then -- collideY() -- cause it might also touch the top / ceiling
    --     self.speedY = 0
    --     self.posY = y
    --     -- print("hello")
    -- end

    if btnp(2) and self:canJump() then
        self.speedY = -self.jumpSpeed

    elseif self:collideY() then -- collideY() -- cause it might also touch the top / ceiling
        self.speedY = 0
        self.posY = y
        -- print("hello")
    end
    ----------
end

function Ghost:collideLeft()
    local left = self.posX + 2
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end

    return false
end

function Ghost:collideRight()
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Ghost:collideX()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    -- Verifica os 4 cantos horizontalmente
    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Ghost:collideUp()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY

    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    return false
end

function Ghost:collideDown()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1 -- self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end
    return false
end

function Ghost:collideY()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    -- Verifica os 4 cantos verticalmente
    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Ghost:canJump()
    return self:isOnFloor()
end

function Ghost:isOnFloor()
    return self:collideDown()
end

function Ghost:animationState()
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

function Ghost:setRevive()
    self.revive = true
    self.currAnimSprite = self.animSprites.revive
end

function Ghost:unsetRevive()
    self.revive = false
    self.currAnimSprite = self.animSprites.idle
end

function Ghost:setInteract()
    self.interact = true
end

function Ghost:unsetInteract()
    self.interact = false
end

function Ghost:setDead()
    self.dead = true
    self.currAnimSprite = self.animSprites.dead
end

function Ghost:unsetDead()
    self.dead = false
    self.currAnimSprite = self.animSprites.idle
end