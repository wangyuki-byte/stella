local containers=require("containers")
local Storage={}
for _,size in ipairs({5,6}) do
    local name="stella_house_storage_"..size.."x"..size
    local widget={slotpos={},slotbg={},pos=Vector3(0,160,0),side_align_tip=0,
        bgatlas="images/stella_house/house_storage_frame.xml",bgimage="house_storage_frame.tex",
        stella_house_storage=true,stella_frame_width=size==5 and 400 or 480,
        stella_frame_height=size==5 and 444 or 520,stella_grid_y=size==5 and -5 or -6}
    for row=1,size do
        for column=1,size do
            widget.slotpos[#widget.slotpos+1]=Vector3((column-(size+1)/2)*64,((size+1)/2-row)*64+widget.stella_grid_y,0)
            widget.slotbg[#widget.slotbg+1]={atlas="images/stella_house/house_item_slot.xml",image="house_item_slot.tex"}
        end
    end
    containers.params[name]={widget=widget,type="chest",acceptsstacks=true}
    containers.MAXITEMSLOTS=math.max(containers.MAXITEMSLOTS,size*size)
end
function Storage.WidgetName(style)
    return style=="storage_shelf" and "stella_house_storage_6x6" or "stella_house_storage_5x5"
end
return Storage
