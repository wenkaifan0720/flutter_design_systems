((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={dgk:function dgk(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},dgl:function dgl(){},c2a:function c2a(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},dgi:function dgi(){},boR:function boR(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.Ws$=d
_.dB$=e
_.ad$=f
_.a=null},dd5:function dd5(d,e,f,g,h,i,j){var _=this
_.dw=d
_.y1=e
_.y2=f
_.cr$=g
_.a2$=h
_.bh$=i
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
_.dx=$},beB:function beB(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},dgh:function dgh(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[131],A)
D=c[386]
A.dgk.prototype={
bzG(d){var x=this.c
return d.Vf(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.an(B.a(["scrollOffset: "+B.aH(x.a),"crossAxisOffset: "+B.aH(x.b),"mainAxisExtent: "+B.aH(x.c),"crossAxisExtent: "+B.aH(x.d)],y.x),", ")+")"}}
A.dgl.prototype={}
A.c2a.prototype={
aPV(d){var x=this.b
return x>1e-10?this.a*C.h.iI(d,x):0},
aPU(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.h.c6(d/x)-1)
return 0},
c7u(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a8s(d){var x=this,w=x.a,v=C.q.a7(d,w)
return new A.dgk(C.q.iI(d,w)*x.b,x.c7u(v*x.c),x.d,x.e)},
aHx(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iI(d-1,this.a)+1)-(x-this.d)}}
A.dgi.prototype={}
A.boR.prototype={
N(d){return"crossAxisOffset="+B.aH(this.w)+"; "+this.bFM(0)}}
A.dd5.prototype={
eB(d){if(!(d.b instanceof A.boR))d.b=new A.boR(!1,null,null)},
sbAA(d){var x=this
if(x.dw===d)return
if(B.ba(d)!==B.ba(x.dw)||d.h7(x.dw))x.ae()
x.dw=d},
Vv(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.P.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dw.Ys(a8)
t=u.aPV(w)
s=isFinite(v)?u.aPU(v):a7
if(a6.a2$!=null){r=a6.aH2(t)
a6.HC(r,s!=null?a6.aH3(s):0)}else a6.HC(0,0)
q=u.a8s(t)
if(a6.a2$==null)if(!a6.aim(t,q.a)){p=u.aHx(a9.gHB())
a6.dy=D.yS(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.HS()
return}o=q.a
n=o+q.c
m=a6.a2$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a8s(k)
h=i.c
g=a6.aL0(a8.Vf(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a2$
h.toString
h.lR(q.bzG(a8))
j=a6.a2$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.as(a6).m("aA.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a8s(k)
e=i.c
a0=a8.Vf(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ad$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aL_(a0,j)
if(g==null){d=!0
break}}else g.lR(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bh$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.We(a8,t,m,o,n)
a4=a6.Hw(a8,Math.min(x,o),n)
a5=a6.L0(a8,o,n)
a6.dy=D.yS(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.HS()}}
A.beB.prototype={
boO(d){return new A.dgh(this.to,this.x1,null)}}
A.dgh.prototype={
aL(d){var x,w=null
y.v.a(d)
x=new B.ay(w,y.F)
x.ar(w,y.d)
x=new A.dd5(this.f,d,B.av(y.e,y.g),0,w,w,x)
x.aK()
return x},
aY(d,e){e.sbAA(this.f)},
aJt(d,e,f,g,h){var x,w
this.bFN(d,e,f,g,h)
x=this.f.Ys(d)
w=this.d.gt4()
w.toString
w=x.aHx(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.dgk,A.dgl,A.dgi])
w(A.c2a,A.dgl)
w(A.boR,D.ua)
w(A.dd5,D.M4)
w(A.beB,D.bFs)
w(A.dgh,D.FQ)})()
B.cw(b.typeUniverse,JSON.parse('{"boR":{"ua":[],"a4T":[],"fc":["I"],"RR":[],"eO":[]},"dd5":{"M4":[],"jk":[],"aA":["I","ua"],"P":[],"aU":[],"aA.1":"ua","aA.0":"I"},"beB":{"i":[],"b":[]},"dgh":{"FQ":[],"aR":[],"b":[]}}'))
var y={d:B.M("cH"),x:B.M("o<m>"),F:B.M("ay<cH>"),g:B.M("I"),z:B.M("t4"),t:B.M("boR"),v:B.M("a4U"),c:B.M("ua"),e:B.M("w")}};
(a=>{a["sIrliMaa2LK4Gpsd5JR+tF9jyp4="]=a.current})($__dart_deferred_initializers__);