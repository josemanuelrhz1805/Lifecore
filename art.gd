# Pixel art propio: cada letra es un color
const PAL = {"g":"5ac54f","G":"2b8a4a","l":"a8e85f","t":"8a5a34","r":"e8435a","p":"ff7ab6","y":"ffd83d","w":"f4f4f4","o":"f08a2c","b":"c98a52","k":"1b1b2a","c":"3f9a8a"}
const A = [
"............|............|.....l......|..l..g...l..|..g..g..g...|...g.gl.g...|.g.g.gg.g.g.|..gggGgggg..|...GGGGGG...",
"............|............|............|............|....ll......|..llgggll...|.lgggGggggl.|.gGggggGggg.|.GGGGGGGGGG.",
"............|...ppp......|..ppypp.rr..|...ppp.rryr.|....G...rrr.|....G.g..G..|..g.Gg...G..|...gG..g.G..|....G...gG..",
"............|............|....gggg....|..gglllggg..|.gglggrggGg.|.grggggggGg.|ggggGgrgGGGg|.GGgrGGGGGG.|..GGGGGGGG..",
"....gggg....|..gglllggg..|.gllgggggGg.|.glgggggGGg.|ggggggGggGGg|gggGggggGGGg|.GGGGGGGGGG.|...GGttGG...|.....tt.....|.....tt.....|....tttt....",
"............|....ww......|...ww..ww...|....ww.ww...|...ykyky....|..yykykyyk..|..yykykyy...|...ykyky....",
"......w..w..|......w..w..|......wp.wp.|......wwwww.|......wkwwwp|...wwwwwwww.|.wwwwwwwww..|wwwwwwwww...|..ww...ww...",
"............|............|..www..www..|..wkw..wkw..|..gggggggg..|.gggggggggg.|.gkkkkkkkkg.|.ggllllllgg.|GG.gg..gg.GG",
"............|.o........o.|.oo......oo.|.oooooooooo.|.ookooookoo.|.wwoooooww..|..wwwkkwww..|...wwwwww...",
"t..t....t..t|.tt......tt.|..t......t..|...bbbbbb...|..bkbbbbkb..|..bbbbbbbb..|...bwwwwb...|....wkkw....|....bbbb....",
"............|............|....cccc....|..cclcclcc..|.clccGGcclc.|ccccGccGccccgg|cGGGGGGGGGcgk|.gg.....gg.g",
"....tttt....|...tttttt...|...twwwwt...|...twkwkw...|...twwwww...|....pppp....|...wppppw...|....pppp....|....pppp....|....k..k....",
".....G......|..l..G..l...|...l.G.l....|.gg..G..gg..|..ggGGGgg...|.l..ggg..l..|..lggGggl...|....GGG.....",
"..t......t..|..tt....tt..|..tttttttt..|..tyytyytt..|..tyktykt...|..ttyoytt...|..tbbbbbt...|...bbbbb....|....y..y....",
"..k......k..|..kw....wk..|..kkkkkkkk..|..kkkkkkkk..|..kykkkkyk..|..wwkkkkww..|...wwkkww...|....wwww....",
]
static func textures():
	var out = []
	for art in A:
		var rows = art.split("|")
		var img = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in min(rows[y].length(), 14):
				if PAL.has(rows[y][x]):
					img.set_pixel(x + 2 - int(rows[y].length() > 12), y + 15 - rows.size(), Color(PAL[rows[y][x]]))
		var line = img.duplicate()
		for y in 16:
			for x in 16:
				if img.get_pixel(x, y).a == 0:
					for d in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
						var q = Vector2i(x, y) + d
						if q.x >= 0 and q.x < 16 and q.y >= 0 and q.y < 16 and img.get_pixel(q.x, q.y).a > 0:
							line.set_pixel(x, y, Color("14202e"))
		out.append(ImageTexture.create_from_image(line))
	return out
