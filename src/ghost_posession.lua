frames = {1,1, 9,9, 11, 13, 32, 24}
min_frame = 1
max_frame = 8.9
sprite = min_frame

function _update()
    if sprite < max_frame then
        sprite = sprite + .1

    else
        sprite = min_frame
    end
end

function _draw()
    cls()
    spr(frames[flr(sprite)], 60, 60,2,2)
end