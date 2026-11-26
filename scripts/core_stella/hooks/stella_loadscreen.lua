local Random_Text = {
    "[星璃]星辉会指引我们前进的道路。",
    "[星璃]即使黑夜降临，星辰也会守护你。",
    "[星璃]在星光的祝福下，勇敢前行吧！",
    "[星璃]星光下的每一步，都是新的冒险。",
    '[星璃]愿你的旅途如夜空般璀璨。',
    '[星璃]星辰为你点亮前方的路。',
}


AddClassPostConstruct("widgets/redux/loadingwidget", function(self)
    local image = "stella_load_2"
    if self.legacy_fg ~= nil then
        self.legacy_fg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
        self._specialbg = false
    end
    if self.bg ~= nil then
        self.bg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
        self._specialbg = false
    end

    local old_RepickImage = self.RepickImage
    self.RepickImage = function(self, ...)
        old_RepickImage(self, ...)
        if self.legacy_fg ~= nil then
            self.legacy_fg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
            self._specialbg = false
        end
        if self.bg ~= nil then
            self.bg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
            self._specialbg = false
        end
    end
    local old_OnUpdate = self.OnUpdate
    self.OnUpdate = function(self, ...)
        if self.legacy_fg ~= nil then
            self.legacy_fg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
            self.legacy_fg:SetTint(1, 1, 1, 1)
            self._specialbg = false
        end
        if self.bg ~= nil then
            self.bg:SetTexture("images/load_ui/" .. image .. ".xml", image .. ".tex", image .. ".tex")
            self.bg:SetTint(1, 1, 1, 1)
            self._specialbg = false
        end
        if self.loading_tip_icon ~= nil then
            self.loading_tip_icon:SetTexture("images/load_ui/stella_load_menu.xml", "stella_load_menu.tex",
                "stella_load_menu.tex")
        end
        old_OnUpdate(self, ...)
    end
end)

AddGlobalClassPostConstruct("loadingtipsdata", "LoadingTipsData", function(self)
    local old_PickLoadingTip = self.PickLoadingTip
    self.PickLoadingTip = function(self, loadingscreen, ...)
        local old_tipdata = old_PickLoadingTip(self, loadingscreen, ...)
        if old_tipdata == nil then
            old_tipdata = {}
        end
        old_tipdata.text = Random_Text[math.random(#Random_Text)]
        old_tipdata.atlas = "images/load_ui/stella_load_menu.xml"
        old_tipdata.icon = "stella_load_menu.tex"
        return old_tipdata
    end
end)
