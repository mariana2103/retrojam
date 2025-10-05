-- sprite animation "class"
SpriteAnim = {}
SpriteAnim.__index = SpriteAnim

function SpriteAnim:new(config)
  local obj = {
    frames = config.frames or {1},
    speed = config.speed or 0.2,
    loop = config.loop or false,
    width = config.width or 1,
    height = config.height or 1,
    timer = 0,
    current = 1,
    playing = false,
    paused = false,
    flipX = false
  }
  setmetatable(obj, self)
  return obj
end

function SpriteAnim:update()
  if not self.playing or self.paused then return end

  self.timer = self.timer + self.speed
  if self.timer >= 1 then
    self.timer = 0
    self.current = self.current + 1

    if self.current > #self.frames then
      if self.loop then
        self:reset()
      else
        self:reset()
        self:stop()
      end
    end
  end
end

function SpriteAnim:draw(x, y)
  spr(self.frames[self.current], x, y, self.width, self.height, self.flipX)
end

function SpriteAnim:play()
  self.playing = true
  self.paused = false
end

function SpriteAnim:stop()
  self.playing = false
  self.paused = false
  self:reset()
  self.timer = 0
end

function SpriteAnim:pause()
  if self.playing then
    self.paused = true
  end
end

function SpriteAnim:unpause()
  if self.playing then
    self.paused = false
  end
end 

function SpriteAnim:reset()
  self.current = 1
end
