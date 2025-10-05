Button = {}
Button.__index = Button

function Button:new(config)
    local obj = {
        states  ={177, 178},
        currentStateSpr = 177,
        isOn = true,
        posX = config.posX,
        posY = config.posY
    }
    setmetatable(obj, Button)
    return obj
end

function Button:onPressed()
    sfx(1)
    if self.isOn then
            self.currentStateSpr = self.states[2]
            self.isOn = false
        else
            self.currentStateSpr = self.states[1]
            self.isOn = true
        end
    
end


function Button:draw()
    spr(self.currentStateSpr, self.posX, self.posY)
    print(self.currentStateSpr, 20,0)
end