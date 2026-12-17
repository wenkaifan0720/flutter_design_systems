((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={d0I:function d0I(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},d0J:function d0J(){},bR3:function bR3(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bR2:function bR2(){},beY:function beY(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.SV$=d
_.dH$=e
_.ae$=f
_.a=null},cYo:function cYo(d,e,f,g,h,i,j){var _=this
_.da=d
_.y1=e
_.y2=f
_.cA$=g
_.a3$=h
_.bA$=i
_.b=_.dy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=j
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
nzF(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hw:x
return new A.bFm(f,new G.U0(g,h,!0,!0,!0,0,D.bsP(),x),i,C.x,!1,d,x,w,x,!1,x,0,x,x,h,F.Ib,e,x,x,C.m,C.aH,x)},
bFm:function bFm(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
_.to=d
_.x1=e
_.dx=f
_.c=g
_.d=h
_.e=i
_.f=j
_.r=k
_.w=l
_.x=m
_.y=n
_.z=o
_.Q=p
_.as=q
_.at=r
_.ax=s
_.ay=t
_.ch=u
_.CW=v
_.cx=w
_.cy=x
_.a=a0},
d0H:function d0H(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[112],A)
E=c[1365]
D=c[359]
F=c[381]
G=c[350]
A.d0I.prototype={
blS(d){var x=this.c
return d.RL(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.aC(B.a(["scrollOffset: "+B.aC(x.a),"crossAxisOffset: "+B.aC(x.b),"mainAxisExtent: "+B.aC(x.c),"crossAxisExtent: "+B.aC(x.d)],y.x),", ")+")"}}
A.d0J.prototype={}
A.bR3.prototype={
aGX(d){var x=this.b
return x>1e-10?this.a*C.i.iG(d,x):0},
aGW(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cc(d/x)-1)
return 0},
bR8(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a3w(d){var x=this,w=x.a,v=C.q.a5(d,w)
return new A.d0I(C.q.iG(d,w)*x.b,x.bR8(v*x.c),x.d,x.e)},
azf(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iG(d-1,this.a)+1)-(x-this.d)}}
A.bR2.prototype={}
A.beY.prototype={
N(d){return"crossAxisOffset="+B.aC(this.w)+"; "+this.brs(0)}}
A.cYo.prototype={
eR(d){if(!(d.b instanceof A.beY))d.b=new A.beY(!1,null,null)},
sbmH(d){var x=this
if(x.da===d)return
if(B.b_(d)!==B.b_(x.da)||d.hg(x.da))x.ag()
x.da=d},
S_(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.O.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.da.UF(a8)
t=u.aGX(w)
s=isFinite(v)?u.aGW(v):a7
if(a6.a3$!=null){r=a6.ayL(t)
a6.Fs(r,s!=null?a6.ayM(s):0)}else a6.Fs(0,0)
q=u.a3w(t)
if(a6.a3$==null)if(!a6.ach(t,q.a)){p=u.azf(a9.gFr())
a6.dy=D.xa(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.FG()
return}o=q.a
n=o+q.c
m=a6.a3$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a3w(k)
h=i.c
g=a6.aCD(a8.RL(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.lG(q.blS(a8))
j=a6.a3$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ah(a6).l("ay.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a3w(k)
e=i.c
a0=a8.RL(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aCC(a0,j)
if(g==null){d=!0
break}}else g.lG(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bA$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.SL(a8,t,m,o,n)
a4=a6.Fn(a8,Math.min(x,o),n)
a5=a6.Is(a8,o,n)
a6.dy=D.xa(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.FG()}}
A.bFm.prototype={
bbT(d){return new A.d0H(this.to,this.x1,null)}}
A.d0H.prototype={
aK(d){var x=new A.cYo(this.f,y.v.a(d),B.az(y.e,y.g),0,null,null,B.aT())
x.aI()
return x},
b_(d,e){e.sbmH(this.f)},
aB8(d,e,f,g,h){var x,w
this.brt(d,e,f,g,h)
x=this.f.UF(d)
w=this.d.gqs()
w.toString
w=x.azf(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.d0I,A.d0J,A.bR2])
w(A.bR3,A.d0J)
w(A.beY,D.rR)
w(A.cYo,D.J8)
w(A.bFm,D.buQ)
w(A.d0H,D.DG)})()
B.cz(b.typeUniverse,JSON.parse('{"beY":{"rR":[],"a_Q":[],"fc":["I"],"Oo":[],"eU":[]},"cYo":{"J8":[],"iO":[],"ay":["I","rR"],"O":[],"aY":[],"ay.1":"rR","ay.0":"I"},"bFm":{"i":[],"b":[]},"d0H":{"DG":[],"aU":[],"b":[]}}'))
var y={x:B.L("o<l>"),g:B.L("I"),z:B.L("qI"),t:B.L("beY"),v:B.L("a_R"),c:B.L("rR"),e:B.L("x")};(function constants(){E.aw7=new B.kM(0.4,0,1,1)
E.a71=new B.af(16,0,4,0)
E.axW=new B.K(20,0,20,3)
E.aRf=new B.cl([C.iF,C.RN,C.jK,C.RM],B.L("cl<h_,cv>"))
E.O5=new B.V(5,"scrolledUnder")})()};
(a=>{a["PhdtM1V6GdCpoeK22fh3pAUk8yE="]=a.current})($__dart_deferred_initializers__);