function _init()
  x = 64
  y = 64
  dx = 1
end

-- update runs every frame
function _update()
  x = x + dx
  if x > 120 or x < 0 then
    dx = -dx
  end
end

-- draw runs every frame
function _draw()
  cls()
  spr(3,x,y)
end