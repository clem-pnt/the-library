extends Control
const SERIF = preload("res://art/LiberationSerif-Regular.ttf")
const MONO = preload("res://art/LiberationMono-Regular.ttf")
const SANS = preload("res://art/LiberationSans-Regular.ttf")
const BONE = Color("f6edd6")
const GOLD = Color("e9be78")
const INK = Color("28221d")
const WINE = Color("902e1b")
var g
var hits = []
func txt(value,x,y,size,font=MONO,color=BONE,width=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
 draw_string(font,Vector2(x,y),value,align,width,size,color)
func center(value,y,size,font=MONO,color=BONE):
 txt(value,0,y,size,font,color,1280,HORIZONTAL_ALIGNMENT_CENTER)
func panel(x,y,w,h,tint):
 draw_rect(Rect2(x,y,w,h),tint)
func paragraph(value,x,y,w,font=SANS,size=23,tint=INK):
 for line in value.split("\n"):
  draw_multiline_string(font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,w,size,-1,tint)
  y+=maxf(1,font.get_multiline_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,w,size).y)+6
func _draw():
 if g==null:return
 hits.clear()
 var ratio = minf(size.x/1280,size.y/720)
 draw_set_transform((size-Vector2(1280,720)*ratio)*.5,0,Vector2.ONE*ratio)
 if g.mode=="walk":
  draw_circle(Vector2(640,360),2.1,BONE)
  if g.prompt!="":
   panel(385,440,510,45,Color(0,0,0,.78))
   center(g.prompt,470,21)
  if g.elapsed<6:
   panel(35,42,347,74,Color(0,0,0,.64))
   txt("SORNE    /    "+g.data.number,55,67,16,MONO,GOLD)
   txt(g.data.title,53,102,34,SERIF)
  if g.sub!="" and g.sub_time>0:
   panel(195,610,890,50,Color(0,0,0,.8))
   center(g.sub,642,23,SANS)
 elif g.mode=="read":
  panel(-2000,-2000,5300,4700,Color(0,0,0,.83))
  panel(255,60,770,600,BONE)
  var f = g.data.files[g.page]
  txt(f[1],315,137,19,MONO,WINE)
  txt(f[0],312,202,45,SERIF,INK)
  panel(315,226,650,2,WINE)
  paragraph(f[2],315,281,650)
  txt("ENTRÉE    /    Ranger",315,611,18,MONO,WINE)
 elif g.mode=="code":
  panel(300,131,680,454,Color("141413f8"))
  center("M A C H I N E    D E    R E T O U R",210,19,MONO,GOLD)
  center("Cote du fonds  "+g.data.number,276,43,SERIF)
  center((g.code+"___").left(3),397,95)
  center("0 – 9    /    Entrée pour valider",482,21)
  center(g.message,538,20,MONO,GOLD)
