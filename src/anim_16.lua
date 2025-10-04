function _init()
    min_frame = 1
    max_frame = 2.9
    frame = min_frame
    frames = {9,11}
end
function _update()

    if frame < max_frame then
        frame = frame + .1

    else
        frame = min_frame
    end
end

function _draw()
  cls()
  spr(frames[flr(frame)], 60, 60,2,2)
end