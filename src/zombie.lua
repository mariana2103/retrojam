Zombie = {}
Zombie.__index = Zombie

TILE_FLAGS_ZOMBIE = {
    solid = 1,
    button = 4,
    push = 5,
    elevator = 6,
    spikes = 7,
}

function Zombie:new(config)
    local obj = {
        animSprites = {idle={64, 66}, run={66,68}, jump={78}, activating={70, 72, 74, 76, 64}, deactivating={64,64, 96, 96, 98, 98, 100, 102, 104}},
        currAnimString = "activating",
        currAnimFrameInd = 1,
        animSpeed = config.animSpeed or 0.2,
        posX = config.posX or 30,
        posY = config.posY or 48,
        maxSpeedX = config.maxSpeedX or 2,
        maxSpeedY = config.maxSpeedY or 5,
        jumpSpeed = config.jumpSpeed or 7,
        speedX = 0,
        speedY = 0,
        timer = 0,
        accel = config.accel or 1,
        gravity = config.gravity or 1,
        deactivating = false, -- bool deactivating will tell when the Zombie should deactivating into zombie
        activating = true,
        interact = false,
        playing = false,
        paused = false,
        flipX = false,
        interactable = nil,
        ghost = nil,
        used = false
    }
    setmetatable(obj, Zombie)
    return obj
end

function Zombie:update()
     
    if btnp(5) and self.interact and self.interactable ~= nil then
            self.interactable:onPressed()
        end
    -- always update the sprite
    -- self:spriteUpdate()

    if self.deactivating or self.activating then
        self:animationState()
        self:spriteUpdate()
        return
    end

    -- Leaving zombie
    if btnp(3) then
        self.ghost.posX = self.posX
        self.ghost.posY = self.posY
        self.used = true
        self.deactivating = true
        self.playing = false
    end

    self:movement()
    self:animationState()
    self:spriteUpdate()
end

function Zombie:IsNearButton(buttonPos, buttons)
    for i, buttonPos in ipairs(buttonPos) do
        local inRange = (buttonPos.y - self.posY) < 13
        if self.flipX == false and self:collideRightPos(buttonPos) and inRange then
            self:setInteract(buttons[i])
            return self.interact
        elseif self.flipX == true and self:collideLeftPos(buttonPos) and inRange then
            self:setInteract(buttons[i])
            return self.interact
        end
    end
    self:unsetInteract()
    return self.interact
end

function Zombie:collideRightPos(buttonPos) 
    return abs((self.posX + 16) - buttonPos.x) < 16
end

function Zombie:collideLeftPos(buttonPos) 
    return abs(self.posX - (buttonPos.x + 16)) < 16
end

function Zombie:spriteUpdate()
  if not self.playing or self.paused then return end
  self.timer = self.timer + self.animSpeed
  if self.timer >= 1 then
    self.timer = 0
    self.currAnimFrameInd = self.currAnimFrameInd + 1

    if self.currAnimFrameInd > #self.animSprites[self.currAnimString] then
        self:animReset()
        if not self:isAnimLoop() then
            self:animStop()
            self.currAnimFrameInd = #self.animSprites[self.currAnimString]
        end
    end
  end
end

function Zombie:spriteDraw(x, y)
  spr(self.animSprites[self.currAnimString][self.currAnimFrameInd], flr(x + 0.5), flr(y + 0.5), 2, 2, self.flipX)
end

function Zombie:draw()

    self:spriteDraw(self.posX, self.posY)

    if self.currAnimString == "activating" and self.playing and not self.paused then
        text = "press down to leave zombie body" 
        rectfill(0, 8, #text * 4, 14, 1) -- 1 is bg_color = 
        print(text, 1, 9, 7)

        -- text = "press the down arrow \nto leave the zombie body"
        -- rectfill(0, 8, #text * 2 + 4, 20, 1) -- 1 is bg_color = 
        -- print(text, 1, 9, 7)
    end
    
    -- if self.animSprites[self.currAnimString] then
    --     self.animSprites[self.currAnimString]:draw(flr(self.posX + 0.5), flr(self.posY + 0.5))
    --     -- self.animSprites[self.currAnimString]:draw(self.posX, self.posY)
    -- end
end

function Zombie:movement()
    local x = self.posX
    local y = self.posY

    -- HORIZONTAL MOVEMENT
    -- Left / A
    if btn(0) and self.speedX > -self.maxSpeedX then
        self.speedX = self.speedX - self.accel
        self.flipX = true
    end

    -- Right / D
    if btn(1) and self.speedX < self.maxSpeedX then
        self.speedX = self.speedX + self.accel
        self.flipX = false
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

    if self:collideX(TILE_FLAGS_ZOMBIE["solid"]) then
        self.posX = x
    end

    if self:collideSpike() then

        run()
    end

    if self:finishButton() then
        if level == 1 then
            level = 2
            load("level2.p8")
            run()
        end
        if level == 2 then
            level = 3
            load("level3.p8")
            run()
        end
        if level == 3 then
            level = 1
            load("level1.p8")
            run()
        end

        run()
    end

    if(self:collideX(TILE_FLAGS_ZOMBIE["button"])) then
        run()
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
        sfx(0)
        self.speedY = -self.jumpSpeed
        
    elseif self:collideY(TILE_FLAGS_ZOMBIE["solid"]) then -- collideY() -- cause it might also touch the top / ceiling
        self.speedY = 0
        self.posY = y
        -- print("hello")
    end
    ----------
end

function Zombie:collideLeft(tileBit)
    local left = self.posX + 2
    local top = self.posY
    local bottom = self.posY + 2 * 8

    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end

    return false
end

function Zombie:collideRight(tileBit)
    local right = self.posX + 2 * 7
    local top = self.posY
    local bottom = self.posY + 2 * 8

    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    return false
end


function Zombie:collideX(tileBit)
    local left   = self.posX + 2
    local right  = self.posX + 2 * 7
    local top    = self.posY + 3
    local bottom = self.posY + 2 * 8 - 1
    local midY   = (top + bottom) / 2

    -- Verifica cantos e meio verticalmente
    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    -- Verifica no meio da altura
    if fget(mget(left/8, midY/8), tileBit) then return true end
    if fget(mget(right/8, midY/8), tileBit) then return true end

    return false
end


function Zombie:collideUp(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local top = self.posY

    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    return false
end

function Zombie:collideDown(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local bottom = self.posY + 2 * 8 -- self.posY + 2 * 8 - 1

    if fget(mget(left/8, bottom/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end
    return false
end

function Zombie:collideY(tileBit)
    local left   = self.posX + 2
    local right  = self.posX + 2 * 7
    local top    = self.posY + 6
    local bottom = self.posY + 2 * 8 - 1
    local midX   = (left + right) / 2

    -- Verifica cantos
    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    -- Verifica no meio da largura
    if fget(mget(midX/8, top/8), tileBit) then return true end
    if fget(mget(midX/8, bottom/8), tileBit) then return true end

    return false
end


function Zombie:collideSpike()
    local left = self.posX - 3
    local right = self.posX + 10
    local top = self.posY
    local bottom = self.posY + 2 * 7 - 1

    if fget(mget(left/8, top/8), 7) then return true end
    if fget(mget(right/8, top/8), 7) then return true end
    if fget(mget(left/8, bottom/8), 7) then return true end
    if fget(mget(right/8, bottom/8), 7) then return true end
    
end

function Zombie:finishButton()
    local left = self.posX - 3
    local right = self.posX + 10
    local top = self.posY
    local bottom = self.posY + 2 * 7 - 1

    if fget(mget(left/8, top/8), 5) then return true end
    if fget(mget(right/8, top/8), 5) then return true end
    if fget(mget(left/8, bottom/8), 5) then return true end
    if fget(mget(right/8, bottom/8), 5) then return true end
    
end

function Zombie:canJump()
    return self:isOnFloor()
end

function Zombie:isOnFloor()
    return self:collideDown(TILE_FLAGS_ZOMBIE["solid"])
end

function Zombie:animationState()

    local tempAnimString = self.currAnimString

    -- if this is true, we dont want to change anything
    if self.deactivating then
        tempAnimString = "deactivating"
    elseif self.activating then
        tempAnimString = "activating"
    elseif not self:isOnFloor() then
        tempAnimString = "jump"
    elseif self.speedX == 0 and self.speedY == 0 then
        tempAnimString = "idle"
    elseif self.speedX ~= 0 then
        tempAnimString = "run"
    end

    if tempAnimString ~= self.currAnimString then
        --self:animStop()
        self.currAnimString = tempAnimString
        self:animPlay()
    end
end

function Zombie:setDeactivating()
    self.playing = true
    self.deactivating = true
end

function Zombie:setInteract(obj)
    self.interactable = obj
    self.interact = true
end

function Zombie:unsetInteract()
    self.interactable = nil
    self.interact = false
end

function Zombie:setActivating()
    self.activating = true
end

function Zombie:unsetActivating()
    self.activating = false
end

function Zombie:animPlay()
  self:animReset()
  self.playing = true
  self.paused = false
end

function Zombie:animStop()

--   if self.activating then
--     self:unsetActivating()
--   end
    self.playing = false
    self.paused = false
    self.timer = 0
    self:unsetActivating()
    if self.used then
        sfx(3)
        self.ghost:setActivating()
        self.ghost.deactivating = false
        self.ghost.activating = true
        self.ghost.interact = false
        self.ghost.playing = true
        self.ghost.paused = false
        self.ghost.flipX = false
        self.ghost.interactable = nil
    end
end

function Zombie:animPause()
  if self.playing then
    self.paused = true
  end
end

function Zombie:animUpause()
  if self.playing then
    self.paused = false
  end
end 

function Zombie:animReset()
  self.currAnimFrameInd = 1
  self.timer = 0
end

function Zombie:isAnimLoop()
    return self.currAnimString == "idle" or self.currAnimString == "run" or self.currAnimString == "jump"
end

-- function Zombie:canPressButton()
--     if self.speedX > 0 and self:collideRight(TILE_FLAGS_ZOMBIE["button"]) then
--         self:setInteract()
--     elseif self.speedX < 0 and self:collideLeft(TILE_FLAGS_ZOMBIE["button"]) then
--         self:setInteract()
--     end
--     return self.interact
-- end

-- function Zombie:canPushSolid()
--     if self.speedX > 0 and self:collideRight(TILE_FLAGS_ZOMBIE["push"]) then
--         self:setInteract()
--     elseif self.speedX < 0 and self:collideLeft(TILE_FLAGS_ZOMBIE["push"]) then
--         self:setInteract()
--     end
--     return self.interact
-- end

-- function Zombie:elevatorCollide()
--     if self:collideDown(TILE_FLAGS_ZOMBIE["elevator"]) then
--         self:setInteract()
--     end
--     return self.interact
-- end

-- function Zombie:spikesCollide()
--     -- a little more anoying i guess
-- end