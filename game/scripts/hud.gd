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

func local(p):
 var ratio = minf(size.x/1280,size.y/720)
 return (p-(size-Vector2(1280,720)*ratio)*.5)/ratio
func hit(p):
 for i in hits.size():
  if hits[i].has_point(local(p)):return i
 return -1
func dim(amount=.78):
 panel(-2000,-2000,5300,4700,Color(.012,.024,.027,amount))
func rule(x,y,w):
 panel(x,y,w,1,Color("cba873"))
func list_rows(x,y,w,h):
 for j in g.rows.size():
  var selected = j==g.cursor
  var r = Rect2(x,y+h*j,w,h-3)
  hits.append(r)
  if selected:
   draw_rect(r,Color("e9cf9e"))
   panel(x+4,y+h*j+4,3,h-11,WINE)
  var tint = INK if selected else BONE
  txt(g.rows[j],x+20,y+h*j+h*.67,22,SANS,tint)
  var value = ""
  if g.mode=="options" and j<g.OPT.size():
   var v = g.options[g.OPT[j]]
   if g.OPT[j]=="high":value = "Haute" if v else "Basse"
   elif v is bool:value = "Oui" if v else "Non"
   elif j==3:value = str(int(v))+"°"
   else:value = str(roundi(v*100 if j==0 else v))+" %"
   value = "‹   "+value+"   ›"
  elif g.mode in ["keys","bind"] and j<g.options.keys.size():
   value = g.key_label(g.rows[j])
  if value!="":txt(value,x,y+h*j+h*.67,21,MONO,tint,w-20,HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
 if g==null:return
 hits.clear()
 var ratio = minf(size.x/1280,size.y/720)
 draw_set_transform((size-Vector2(1280,720)*ratio)*.5,0,Vector2.ONE*ratio)
 var enter = "A" if g.controller else "Entrée"
 match g.mode:
  "walk":
   draw_circle(Vector2(640,360),3.7,Color(0,0,0,.7))
   draw_circle(Vector2(640,360),2.1,BONE)
   if g.prompt!="":
    panel(385,440,510,45,Color(0,0,0,.78))
    center(g.prompt,470,21)
   if g.elapsed<6:
    panel(35,42,383,74,Color(0,0,0,.64))
    txt("SORNE    /    "+g.data.number,55,67,16,MONO,GOLD)
    txt(g.data.title,53,102,34,SERIF)
   if g.danger!="":
    panel(860,48,380,42,Color(0,0,0,.8))
    txt(g.danger,880,76,20,SANS,GOLD)
   if g.sub!="" and g.sub_time>0 and (g.options.subs or g.sub!=g.data.announcement):
    panel(155,603,970,50,Color(0,0,0,.8))
    center(g.sub,635,23,SANS)
   if g.zone==0 and g.elapsed<18 and g.inventory.is_empty():
    panel(130,660,1020,40,Color(0,0,0,.77))
    center("Lampes vertes   /   Allées 01 et 06        •        "+("X" if g.controller else g.key_label("Dossier"))+"   Dossier        •        "+("Y" if g.controller else g.key_label("Lampe"))+"   Lampe",687,18)
  "title":
   dim(.15)
   panel(-1500,-1200,2050,3000,Color("081111df"))
   rule(79,98,384)
   txt("B I B L I O T H È Q U E    D E    S O R N E",80,133,14,MONO,GOLD)
   txt("La Part",75,232,88,SERIF)
   txt("du silence",74,306,88,SERIF)
   rule(79,345,384)
   list_rows(78,385,385,47)
   txt("FONDS MUNICIPAL     /     15 . XI . 1994",80,664,15,MONO,GOLD)
  "calibrate":
   dim(.31)
   panel(195,425,890,245,Color("071113ed"))
   center("Veille de nuit",487,44,SERIF)
   center("Réglez la lumière pour distinguer les livres au fond de l’allée.",533,22,SANS)
   center("‹       "+str(roundi(g.options.gain*100))+" %       ›",590,29,MONO,GOLD)
   hits = [Rect2(465,551,93,65),Rect2(722,551,93,65)]
   center(enter+"   /   Confirmer",636,18)
  "read":
   panel(450,-1000,3000,3000,Color("090e10dc"))
   panel(486,46,745,628,BONE)
   var f = g.rooms[g.file_zone].files[g.page]
   txt(f[1],534,116,18,MONO,WINE)
   txt(f[0],532,178,42,SERIF,INK)
   panel(534,206,645,2,WINE)
   paragraph(f[2],534,255,634,SANS,22)
   txt(enter+"   /   Ranger",534,627,18,MONO,WINE)
   panel(50,582,365,45,Color("080b0cd9"))
   txt("Pivoter   /   "+("stick droit" if g.controller else "glisser ou ← →"),72,611,18)
  "code":
   dim(.72)
   panel(226,94,828,532,Color("101719f7"))
   center("M A C H I N E    D E    R E T O U R",159,19,MONO,GOLD)
   center("Cote du fonds  "+g.data.number,222,43,SERIF)
   center((g.code+"___").left(3),346,95)
   for k in 12:
    var r = Rect2(248+66*k,390,60,55)
    hits.append(r)
    var selected = (k==g.digit if g.code.length()<3 else k==11)
    draw_rect(r,GOLD if selected else Color("313532"))
    txt(str(k) if k<10 else ("←" if k==10 else "OK"),r.position.x,427,25,MONO,INK if selected else BONE,60,HORIZONTAL_ALIGNMENT_CENTER)
   center("← →   Choisir    /    A   Saisir    /    X   Effacer" if g.controller else "0 – 9    /    Entrée pour valider    /    Échap pour quitter",502,20)
   center(g.message,570,21,MONO,GOLD)
  "pause","dossier","confirm","options","keys","bind":
   dim(.8)
   var titles = {"pause":"En suspens","dossier":"Dossier de prêt","confirm":"Remplacer la sauvegarde ?","options":"Options","keys":"Touches","bind":"Touches"}
   center(titles[g.mode],87,46,SERIF)
   rule(307,114,666)
   if g.mode=="dossier":
    center(g.data.title+"   /   "+(("Porte de droite ouverte" if g.zone<2 else "Rejoignez le pupitre") if g.room.opened else "Deux fiches, puis la cote sous l’horloge"),160,20,SANS,GOLD)
    if g.inventory.is_empty():center("Les lampes vertes signalent les fiches.",219,23,SANS)
    list_rows(309,245,662,47)
   elif g.mode=="pause":
    list_rows(309,150,662,51)
    center("Stick gauche   Marcher     /     Stick droit   Regarder     /     LB   Courir" if g.controller else "Déplacement    "+g.key_label("Avancer")+" "+g.key_label("Gauche")+" "+g.key_label("Reculer")+" "+g.key_label("Droite")+"     /     "+g.key_label("Courir")+"   Courir     /     "+g.key_label("S’accroupir")+"   S’accroupir",565,18)
    center("A   Interagir     /     Y   Lampe     /     X   Dossier     /     B   S’accroupir" if g.controller else g.key_label("Interagir")+"   Interagir     /     "+g.key_label("Lampe")+"   Lampe     /     "+g.key_label("Dossier")+"   Dossier",606,18)
   elif g.mode=="confirm":
    center("Le dossier existant sera remplacé au début de la partie.",216,23,SANS)
    list_rows(309,305,662,56)
   else:list_rows(309,132,662,38)
   center(g.message if g.message!="" else ("Croix   Naviguer     /     A   Valider     /     B   Retour" if g.controller else "Flèches   Naviguer     /     Entrée   Valider     /     Échap   Retour"),675,18,MONO,GOLD)
  "intro","reveal","end","credits":
   dim(.89)
   var content = g.story.ends[g.ending] if g.mode=="end" else g.story[g.mode]
   txt("S O R N E     /     F O N D S    M U N I C I P A L",243,110,16,MONO,GOLD)
   rule(243,138,794)
   txt(content[0],240,212,56,SERIF)
   paragraph(content[1],243,278,794,SANS,24,BONE)
   if g.mode=="reveal":list_rows(243,530,794,53)
   else:txt(enter+"    /    "+{"intro":"Prendre le service","end":"Crédits","credits":"Écran titre"}[g.mode],243,627,20,MONO,GOLD)
  "loading":
   dim(.99)
   center("Le Blanc est passé." if g.retry else g.rooms[g.zone+1].title,349,47,SERIF)
   center("Reprise à l’entrée  /  Fiches conservées" if g.retry else "C L A S S E M E N T    E N    C O U R S",414,19,MONO,GOLD)
  "card":
   dim(1)
   rule(487,292,306)
   center(g.tour.LINES[g.tour.scene],376,52 if g.tour.scene!=14 else 46,SERIF)
   rule(487,435,306)
