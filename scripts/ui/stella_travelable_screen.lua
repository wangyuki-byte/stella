local stella_travelable_screen = require "screen/stella_travelable_screen"

AddClassPostConstruct("screens/playerhud", function(self, anim, owner)
    self.Showstella_travelable_screen = function(_, attach)
        if attach == nil then
            return
        else
            self.stella_travelable_screen = stella_travelable_screen(self.owner, attach)
            self:OpenScreenUnderPause(self.stella_travelable_screen)
            return self.stella_travelable_screen
        end
    end
    self.Closestella_travelable_screen = function(_)
        if self.stella_travelable_screen then
            self.stella_travelable_screen:Close()
            self.stella_travelable_screen = nil
        end
    end
end)
