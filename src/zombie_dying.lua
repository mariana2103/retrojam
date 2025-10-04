frames = {64, 64, 96, 96, 98, 98, 100, 102, 104}
min_frame = 1
max_frame = 9.9
sprite = min_frame

function _update()
    if sprite < max_frame then
        sprite = sprite + .08
    end
end

function _draw()
    cls()
    spr(frames[flr(sprite)], 60, 60,2,2)
end