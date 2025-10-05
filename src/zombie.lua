Zombie = {}
Zombie.__index = Zombie

function Zombie:new(config)
    local obj = {
        animSprites = config.animSprites or {},
        currAnimSprite = config.animSprites.active or nil,
        posX = config.posX or 63,
        posY = config.posY or 30,
        maxSpeedX = config.maxSpeedX or 2,
        maxSpeedY = config.maxSpeedY or 5,
        jumpSpeed = config.jumpSpeed or 5,
        speedX = 0,
        speedY = 0,
        accel = config.accel or 0.5,
        gravity = config.gravity or 1,
        active = false, -- bool active will tell when the ghost should active into zombie
        dead = false,
        interact = false,
    }
    setmetatable(obj, Zombie)
    return obj
end

function Zombie:update()
    if not self.dead and self.active then
        self:movement()
    end
    if self.currAnimSprite then
        self.currAnimSprite:update()
    end
end

function Zombie:draw()
    print(self.currAnimSprite)
    print(self.animSprites.idle)
    if self.currAnimSprite then
        self.currAnimSprite:draw(flr(self.posX + 0.5), flr(self.posY + 0.5))
        -- self.currAnimSprite:draw(self.posX, self.posY)
    end
end

function Zombie:movement()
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

function Zombie:collideLeft()
    local left = self.posX + 2
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(left/8, bottom/8), 0) then return true end

    return false
end

function Zombie:collideRight()
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(right/8, top/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end

    return false
end

function Zombie:collideX()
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

function Zombie:collideUp()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local top = self.posY

    if fget(mget(left/8, top/8), 0) then return true end
    if fget(mget(right/8, top/8), 0) then return true end
    return false
end

function Zombie:collideDown()
    local left = self.posX + 2
    local right = self.posX + self.currAnimSprite.width * 7
    local bottom = self.posY + self.currAnimSprite.height * 8 - 1 -- self.posY + self.currAnimSprite.height * 8 - 1

    if fget(mget(left/8, bottom/8), 0) then return true end
    if fget(mget(right/8, bottom/8), 0) then return true end
    return false
end

function Zombie:collideY()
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

function Zombie:canJump()
    return self:isOnFloor()
end

function Zombie:isOnFloor()
    return self:collideDown()
end

-- also need to reset anim frames when changing state
function Zombie:animationState()
    if not self:inOnFloor() then
        self.currAnimSprite = self.animSprites.jump
    elseif self.speedX == 0 and self.speedY == 0 then
        self.currAnimSprite = self.animSprites.idle
    elseif self.speedX ~= 0 then
        self.currAnimSprite = self.animSprites.run
    elseif self.active then 
        self.currAnimSprite = self.animSprites.active
    elseif self.dead then
        self.currAnimSprite = self.animSprites.dead
    end
end

function Zombie:setActive()
    self.active = true
    self.currAnimSprite = self.animSprites.active
    self.currAnimSprite.play()
end

function Zombie:setInteract()
    self.interact = true
end

function Zombie:unsetInteract()
    self.interact = false
end

function Zombie:setDead()
    self.active = false
    self.dead = true
    self.currAnimSprite = self.animSprites.dead
    self.currAnimSprite.play()
end