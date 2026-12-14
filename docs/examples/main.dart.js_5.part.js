((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,E,B={
mP7(d){var x,w
A:{x=null
if(d instanceof A.ti){w=d.J.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pH){w=d.bl.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
nvQ(d){var x
A:{if(C.b0===d||C.bO===d){x=0.705
break A}if(C.bv===d||C.cA===d){x=0.7109375
break A}if(C.cv===d){x=0.7
break A}if(C.cy===d){x=0.714
break A}x=null}return x},
nvO(d){var x,w,v
A:{if(d instanceof A.ti){x=d.J
w=x.r
v=x.w
v.toString
x=new A.dEF([w,v,x.x,x.Q,d.aZ,d.aG,x.z,x.as,x.at,x.ax,d.ct$,y.a.a(A.N.prototype.ga3.call(d)),d.gK()])
break A}if(d instanceof E.pH){x=d.bl
w=x.r
v=x.w
v.toString
x=new A.dEE([w,v,x.x,d.cA,x.z,x.as,x.at,x.ax,d.al,y.a.a(A.N.prototype.ga3.call(d)),d.gK()])
break A}x=new A.w(y.a.a(A.N.prototype.ga3.call(d)),d.gK())
break A}return x},
nvP(d){var x,w,v,u
A:{x=!1
if(d instanceof A.ti){x=d.ct$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.n9t(w)||y.a.a(A.N.prototype.ga3.call(w)).d<w.afN(C.xe)*1.5
break A}if(d instanceof E.pH){x=d.cA===1
u=d}else{u=null
x=!1}if(x){x=u.bl
if(x.ka().gaW()>0){v=y.a.a(A.N.prototype.ga3.call(u))
x=A.aa(x.ka().gaW(),v.c,v.d)<x.ka().gaW()*1.5}else x=v
break A}x=v
break A}return x},
bs:function bs(d,e,f){this.e=d
this.c=e
this.a=f},
cKD:function cKD(d,e,f,g,h,i){var _=this
_.A=d
_.aa=e
_.bP=_.bq=_.b_=_.al=null
_.rL$=f
_.A$=g
_.dy=h
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=i
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
fNz:function fNz(d){this.a=d},
dG0:function dG0(){},
n9i(d){var x,w={}
w.a=w.b=null
new B.lxu(w).$1(d)
x=w.b
return x==null?w.a:x},
o3X(d){var x=d instanceof A.ti
if(x&&d.ct$>0)return!1
A:{if(x){x=d.afN(C.xe)
break A}if(d instanceof E.pH){x=d.cA===1?d.bl.ka().gaW():0
break A}x=0
break A}return x>0&&d.gK().b<x*1.5},
o4p(d){var x,w
A:{if(d instanceof A.ti){x=d.J
w=x.x
x=x.e
x.toString
x=B.n0A(x)
x=w.a7(x==null?14:x)
break A}if(d instanceof E.pH){x=d.bl
w=x.x
x=x.e
x=x==null?null:B.n0A(x)
x=w.a7(x==null?14:x)
break A}x=14
break A}return x},
n7D(d,e){var x,w,v=B.o4B(d)
if(v==null)return null
x=B.o4p(d)
w=Math.floor(v+0.5)
return new A.dEK(w,w-e*x)},
o4B(d){var x,w
if(d instanceof A.ti&&d.ct$>0||d.fy==null)return null
x=B.n0I(d)
if(x==null)return d.ia(y.a.a(A.N.prototype.ga3.call(d)),C.aN)
try{w=x.b.a.ot(C.aN)
return w}finally{x.m()}},
n9t(d){var x,w
if(d instanceof A.ti){w=d.ct$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.n0I(d)
w.toString
x=w
try{w=x.rF().length
return w===1}finally{x.m()}},
n0I(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.ti){x=d.J
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.aZ===C.Y?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cz(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.N.prototype.ga3.call(d))
w=d.aG||d.aZ===C.Y?t.a(A.N.prototype.ga3.call(d)).b:1/0
o.qi(w,x.a)
x=o
break A}n=d instanceof E.pH
m=k
if(n){m=d.bl.e
x=m
x=x!=null}else x=!1
if(x){l=n?m:d.bl.e
if(l==null)l=y.k.a(l)
x=d.bl
w=x.r
v=x.w
v.toString
u=x.x
t=d.cA===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cz(k,s,t,r,l,w,v,x.ax,u,q)
q.ke(d.cA===1?1/0:Math.max(0,y.a.a(A.N.prototype.ga3.call(d)).b-d.al-1))
x=q
break A}x=k
break A}return x},
n0A(d){var x={}
x.a=null
new B.llI(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
o3W(d){var x,w=A.aM(new A.nX(d),y.i.l("b4.E"))
if(w.length!==1)return!1
x=C.d.gcP(w)
return x>=57344&&x<=63743||x>=983040},
lxu:function lxu(d){this.a=d},
llI:function llI(d){this.a=d},
mP3(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.H)(d),++w){v=d[w]
if(v.bdI(e)&&v.d!=null)return v.d}return null}},D
A=c[0]
C=c[2]
E=c[341]
B=a.updateHolder(c[299],B)
D=c[1300]
B.bs.prototype={
aK(d){var x=d.q(y.p)
x=x==null?null:x.f
if(x==null)x=D.a9k
x=new B.cKD(this.e,x,!1,null,new A.bc(),A.aS())
x.aI()
x.sbv(null)
return x},
b0(d,e){var x
e.sckr(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.safu(x==null?D.a9k:x)}}
B.cKD.prototype={
sckr(d){if(d==this.A)return
this.A=d
this.aJ9()},
safu(d){if(A.bu(d,this.aa))return
this.aa=d
this.aJ9()},
aJ9(){this.aJa()
this.bN()
this.dv()},
aOk(d){var x,w,v=B.mP3(this.aa,d)
if(v!=null)return v
if(d!=null){x=D.dSR.v(0,C.z.i_(d,"packages/")?A.ft(A.a(d.split("/"),y.x),2,null,y.w).aF(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.nvQ(A.aW()):w},
byF(d){var x,w,v,u=this
A:{if(d instanceof A.ti){x=d.J.e
x.toString
break A}if(d instanceof E.pH){w=d.bl.e
x=w
break A}x=null
break A}v=B.nvO(d)
if(d===u.al&&x==u.b_&&v.i(0,u.bq))return u.bP
u.al=d
u.b_=x
u.bq=v
return u.bP=B.o3X(d)||B.n9t(d)?B.n7D(d,u.aOk(B.mP7(d))):null},
aJa(){var x=this
x.bP=x.bq=x.b_=x.al=null},
bC(){this.aJa()
this.ov()},
garI(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.n9i(q)
if(x==null)return 0
w=r.byF(x)
if(w==null)return 0
v=x.cG(q)
u=A.e8(v,new A.q(0,w.b))
t=A.e8(v,new A.q(0,w.a))
s=r.gK().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
aSF(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.n9i(t)
if(x==null||!B.nvP(x))return 0
w=B.n7D(x,this.aOk(B.mP7(x)))
if(w==null)return 0
v=x.cG(t)
u=d/2-(A.e8(v,new A.q(0,w.b)).b+A.e8(v,new A.q(0,w.a)).b)/2
return isFinite(u)?u:0},
i7(d){var x=this.U5(d)
return x==null?null:x+this.aSF(this.gK().b)},
hr(d,e){var x,w=this.A$
if(w==null)return null
x=w.ia(d,e)
if(x==null)return null
return x+this.aSF(w.a0(C.aD,d,w.gc2()).b)},
L(d,e){var x=this.A$
if(x!=null)d.f2(x,new A.q(e.a+0,e.b+this.garI()))},
cL(d,e){var x=this.A$
if(x==null)return!1
return d.iZ(new B.fNz(x),new A.q(0,this.garI()),e)},
iA(d,e){e.j1(0,this.garI(),0,1)}}
B.dG0.prototype={
aT(d){this.t4(d)
$.hm.hb$.a.E(0,this.gtc())},
av(){$.hm.hb$.a.aA(0,this.gtc())
this.q4()}}
var z=a.updateTypes([])
B.fNz.prototype={
$2(d,e){return this.a.da(d,e)},
$S:21}
B.lxu.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pH&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.ti&&d.fy!=null&&!B.o3W(d.J.e.wk(!1)))x.a=d
d.e6(this)},
$S:34}
B.llI.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bQ){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.dKm
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.H)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1572};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bs,A.bb)
w(B.dG0,A.kg)
w(B.cKD,B.dG0)
v(A.dX,[B.fNz,B.llI])
w(B.lxu,A.db)
x(B.dG0,A.HL)})()
A.cy(b.typeUniverse,JSON.parse('{"bs":{"bb":[],"aU":[],"b":[]},"cKD":{"I":[],"bM":["I"],"N":[],"aZ":[]},"RC":{"aG":[],"aN":[],"b":[]}}'))
var y={a:A.L("E"),k:A.L("fx"),x:A.L("o<l>"),p:A.L("RC"),i:A.L("nX"),w:A.L("l")};(function constants(){var x=a.makeConstList
D.dKm=x([],A.L("o<fx>"))
D.a9k=x([],A.L("o<hP>"))
D.e57={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.dSR=new A.as(D.e57,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.L("as<l,r>"))})()};
(a=>{a["90WtXdlSMl9k67XCUCRNZJqdzvQ="]=a.current})($__dart_deferred_initializers__);