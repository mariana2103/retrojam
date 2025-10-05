Ghost = {}
Ghost.__index = Ghost

TILE_FLAGS_GHOST = {
    solid = 0,
    zombieInteraction = 2,
}

function Ghost:new(config)
    local obj = {
        animSprites = {idle={1, 5}, run={1, 3, 5, 7}, jump={9}, activating={46, 34, 32, 13, 11, 9, 9, 1, 1}, deactivating={1,1, 9,9, 11, 13, 32, 34, 46}},
        currAnimString = "activating",
        currAnimFrameInd = 1,
        animSpeed = config.animSpeed or 0.2,
        posX = config.posX or 63,
        posY = config.posY or 30,
        maxSpeedX = config.maxSpeedX or 2,
        maxSpeedY = config.maxSpeedY or 5,
        jumpSpeed = config.jumpSpeed or 7,
        speedX = 0,
        speedY = 0,
        timer = 0,
        accel = config.accel or 0.5,
        gravity = config.gravity or 1,
        deactivating = false, -- bool deactivating will tell when the ghost should deactivating into zombie
        activating = true,
        interact = false,
        playing = true,
        paused = false,
        flipX = false,
        interactable = nil,
    }
    setmetatable(obj, Ghost)
    return obj
end

function Ghost:update()

    -- always update the sprite
    -- self:spriteUpdate()

    if self.deactivating and not self.playing then
        return
    elseif self.deactivating or self.activating then
        self:animationState()
        self:spriteUpdate()
        return
    end

    self:movement()
    self:animationState()
    self:spriteUpdate()
    -- X
    if btn(5) and self.interact and self.interactable ~= nil then
        if self.interactable.used then
            return
        end
        self:didInteraction()
    end
   
end

function Ghost:IsNearHuman(humansPos, humans)
    for i, humanPos in ipairs(humansPos) do
        local inRange = (humanPos.y - self.posY) < 7
        if self.flipX == false and self:collideRightPos(humanPos) and not humans[i].used and inRange then
            self:setInteract(humans[i])
            return self.interact
        elseif self.flipX == true and self:collideLeftPos(humanPos) and not humans[i].used and inRange then
            self:setInteract(humans[i])
            return self.interact
        end
    end
    self:unsetInteract()
    return self.interact
end

function Ghost:collideRightPos(humanPos) 
    return abs((self.posX + 16) - humanPos.x) < 16
end

function Ghost:collideLeftPos(humanPos) 
    return abs(self.posX - (humanPos.x + 16)) < 16
end

function Ghost:spriteUpdate()
  if not self.playing or self.paused then return end
  self.timer = self.timer + self.animSpeed
  if self.timer >= 1 then
    self.timer = 0
    self.currAnimFrameInd = self.currAnimFrameInd + 1

    if self.currAnimFrameInd > #self.animSprites[self.currAnimString] then
        self:animReset()
        if not self:isAnimLoop() then
            self:animStop()
        end
    end
  end
end

function Ghost:spriteDraw(x, y)
  spr(self.animSprites[self.currAnimString][self.currAnimFrameInd], flr(x + 0.5), flr(y + 0.5), 2, 2, self.flipX)
end

function Ghost:draw()

    self:spriteDraw(self.posX, self.posY)

    if self.currAnimString == "deactivating" and self.playing and not self.paused then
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

function Ghost:movement()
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

    if self:collideX(TILE_FLAGS_GHOST["solid"]) then
        self.posX = x
    end

    if self:finishButton() then
        -- ensure `level` exists
        if not level then level = 1 end

        if level == 1 then
            level = 2
            load("level2.p8")
            run()
        elseif level == 2 then
            level = 3
            load("level3.p8")
            run()
        elseif level == 3 then
            level = 1
            load("level1.p8")
            run()
        end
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
        
    elseif self:collideY(TILE_FLAGS_GHOST["solid"]) then -- collideY() -- cause it might also touch the top / ceiling
        self.speedY = 0
        self.posY = y
        -- print("hello")
    end
    ----------
end

function Ghost:collideLeft(tileBit)
    local left = self.posX + 2
    local top = self.posY
    local bottom = self.posY + 2 * 8 - 1

    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end

    return false
end

function Ghost:collideRight(tileBit)
    local right = self.posX + 2 * 7
    local top = self.posY
    local bottom = self.posY + 2 * 8 - 1

    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    return false
end



function Ghost:collideX(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local top = self.posY
    local bottom = self.posY + 2 * 8 - 1
    local midX   = (left + right) / 2

    -- Verifica os 4 cantos horizontalmente
    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end
    
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    -- Verifica no meio da largura
    if fget(mget(midX/8, top/8), tileBit) then return true end
    if fget(mget(midX/8, bottom/8), tileBit) then return true end

    return false
end

function Ghost:collideUp(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local top = self.posY

    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    return false
end

function Ghost:collideDown(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local bottom = self.posY + 2 * 8 -- self.posY + 2 * 8 - 1

    if fget(mget(left/8, bottom/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end
    return false
end

function Ghost:collideY(tileBit)
    local left = self.posX + 2
    local right = self.posX + 2 * 7
    local top = self.posY
    local bottom = self.posY + 2 * 8 - 1 -- local bottom = self.posY + 2 * 8
    local midX   = (left + right) / 2
    
    -- Verifica os 4 cantos verticalmente
    if fget(mget(left/8, top/8), tileBit) then return true end
    if fget(mget(right/8, top/8), tileBit) then return true end
    if fget(mget(left/8, bottom/8), tileBit) then return true end
    if fget(mget(right/8, bottom/8), tileBit) then return true end

    -- Verifica no meio da largura
    if fget(mget(midX/8, top/8), tileBit) then return true end
    if fget(mget(midX/8, bottom/8), tileBit) then return true end

    return false
end

function Ghost:canJump()
    return self:isOnFloor()
end

function Ghost:finishButton()
    local left = self.posX - 3
    local right = self.posX + 10
    local top = self.posY
    local bottom = self.posY + 2 * 7 - 1
    -- use integer tile indices
    local lx = flr(left/8)
    local rx = flr(right/8)
    local ty = flr(top/8)
    local by = flr(bottom/8)

    -- check either flag 5 (push/finish) or 4 (button) to be robust
    if fget(mget(lx, ty), 5) or fget(mget(lx, ty), 4) then return true end
    if fget(mget(rx, ty), 5) or fget(mget(rx, ty), 4) then return true end
    if fget(mget(lx, by), 5) or fget(mget(lx, by), 4) then return true end
    if fget(mget(rx, by), 5) or fget(mget(rx, by), 4) then return true end

    return false
end

function Ghost:isOnFloor()
    return self:collideDown(TILE_FLAGS_GHOST["solid"])
end

function Ghost:animationState()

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
        self:animStop()
        self.currAnimString = tempAnimString
        self:animPlay()
    end
end

function Ghost:setDeactivating()
    self.playing = true
    self.deactivating = true
end

function Ghost:unsetDeactivating()
    self.deactivating = false
end

function Ghost:setInteract(obj)
    self.interactable = obj
    self.interact = true
end

function Ghost:unsetInteract()
    self.interactable = nil
    self.interact = false
end

function Ghost:setActivating()
    self.activating = true
end

function Ghost:unsetActivating()
    self.activating = false
end

function Ghost:animPlay()
  self:animReset()
  self.playing = true
  self.paused = false
end

function Ghost:animStop()

  if self.currAnimString == "activating" then
    self:unsetActivating()
  end
  if self.currAnimString == "deactivating" then
    if self.interactable ~= nil then
        sfx(2, 0, 0, 7)
        self.interactable.ghost = self
        self.interactable.playing = true
        self.interact = false
    end
  end
  self.playing = false
  self.paused = false
  self.timer = 0
  self.currAnimFrameInd = #self.animSprites[self.currAnimString]
--   self:unsetActivating()
end

function Ghost:animPause()
  if self.playing then
    self.paused = true
  end
end

function Ghost:animUpause()
  if self.playing then
    self.paused = false
  end
end 

function Ghost:animReset()
  self.currAnimFrameInd = 1
  self.timer = 0
end

function Ghost:isAnimLoop()
    return self.currAnimString == "idle" or self.currAnimString == "run" or self.currAnimString == "jump"
end

-- function Ghost:isNearHuman()
--     if self:collideRight(TILE_FLAGS_GHOST["zombieInteraction"]) then
--         self:setInteract()
--     else
--         self:unsetInteract()
--     end
--     return self.interact
-- end

-- then we check if is interact and we press sth happens :)

function Ghost:didInteraction()
    -- self.interactable:setActivating()
    self:setDeactivating()
end