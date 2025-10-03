frame = 0
timer = 0

function _update()
  timer += 1
  if timer % 10 == 0 then
    frame = (frame + 1) % 4  -- cycle through 4 frames
  end
end

function _draw()
  cls()
  spr(1 + frame, 60, 60)  -- shows sprite 1,2,3,4 as animation
end