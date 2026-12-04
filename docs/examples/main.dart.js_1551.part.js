((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={clN:function clN(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},clO:function clO(){},blW:function blW(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},blV:function blV(){},aRE:function aRE(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OY$=d
_.dv$=e
_.ae$=f
_.a=null},ciA:function ciA(d,e,f,g,h,i,j){var _=this
_.cU=d
_.y1=e
_.y2=f
_.co$=g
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
kGV(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h6:x
return new A.bd6(f,new G.No(g,h,!0,!0,!0,0,D.b1Q(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.Dw,e,x,x,C.o,C.aA,x)},
bd6:function bd6(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
clM:function clM(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[101],A)
E=c[1143]
D=c[321]
F=c[335]
G=c[312]
A.clN.prototype={
b8q(d){var x=this.c
return d.NX(this.d,x,x)},
H(d){var x=this
return"SliverGridGeometry("+C.e.aT(B.a(["scrollOffset: "+B.au(x.a),"crossAxisOffset: "+B.au(x.b),"mainAxisExtent: "+B.au(x.c),"crossAxisExtent: "+B.au(x.d)],y.x),", ")+")"}}
A.clO.prototype={}
A.blW.prototype={
axX(d){var x=this.b
return x>1e-10?this.a*C.i.jR(d,x):0},
axW(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.eR(d/x)-1)
return 0},
bA7(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
ZR(d){var x=this,w=x.a,v=C.q.ab(d,w)
return new A.clN(C.q.jR(d,w)*x.b,x.bA7(v*x.c),x.d,x.e)},
ar3(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jR(d-1,this.a)+1)-(x-this.d)}}
A.blV.prototype={}
A.aRE.prototype={
H(d){return"crossAxisOffset="+B.au(this.w)+"; "+this.bdL(0)}}
A.ciA.prototype={
f0(d){if(!(d.b instanceof A.aRE))d.b=new A.aRE(!1,null,null)},
sb9b(d){var x=this
if(x.cU===d)return
if(B.aS(d)!==B.aS(x.cU)||d.kh(x.cU))x.af()
x.cU=d},
O7(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cU.Qr(a8)
t=u.axX(w)
s=isFinite(v)?u.axW(v):a7
if(a6.a3$!=null){r=a6.aqA(t)
a6.CD(r,s!=null?a6.aqB(s):0)}else a6.CD(0,0)
q=u.ZR(t)
if(a6.a3$==null)if(!a6.a6v(t,q.a)){p=u.ar3(a9.gCB())
a6.dy=D.tM(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.CO()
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
for(;k>=t;--k){i=u.ZR(k)
h=i.c
g=a6.au6(a8.NX(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.ld(q.b8q(a8))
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
h=B.a9(a6).k("as.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.ZR(k)
e=i.c
a0=a8.NX(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.au5(a0,j)
if(g==null){d=!0
break}}else g.ld(a0)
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
a3=d?n:a9.OO(a8,t,m,o,n)
a4=a6.Cy(a8,Math.min(x,o),n)
a5=a6.Fn(a8,o,n)
a6.dy=D.tM(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.CO()}}
A.bd6.prototype={
aZP(d){return new A.clM(this.to,this.x1,null)}}
A.clM.prototype={
aI(d){var x=new A.ciA(this.f,y.v.a(d),B.ap(y.e,y.g),0,null,null,B.aX())
x.aH()
return x},
aX(d,e){e.sb9b(this.f)},
at5(d,e,f,g,h){var x,w
this.bdM(d,e,f,g,h)
x=this.f.Qr(d)
w=this.d.goL()
w.toString
w=x.ar3(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.X,[A.clN,A.clO,A.blV])
w(A.blW,A.clO)
w(A.aRE,D.pQ)
w(A.ciA,D.Er)
w(A.bd6,D.b3s)
w(A.clM,D.zu)})()
B.cl(b.typeUniverse,JSON.parse('{"aRE":{"pQ":[],"Tf":[],"eX":["D"],"IJ":[],"ev":[]},"ciA":{"Er":[],"hw":[],"as":["D","pQ"],"M":[],"b1":[],"as.1":"pQ","as.0":"D"},"bd6":{"j":[],"b":[]},"clM":{"zu":[],"aZ":[],"b":[]}}'))
var y={x:B.I("p<n>"),g:B.I("D"),z:B.I("or"),t:B.I("aRE"),v:B.I("Th"),c:B.I("pQ"),e:B.I("x")};(function constants(){E.amF=new B.jh(0.4,0,1,1)
E.aGV=new B.ci([C.h2,C.LW,C.hD,C.LV],B.I("ci<fu,c4>"))
E.Iy=new B.T(5,"scrolledUnder")})()};
(a=>{a["B03Em1kXdmTHs2vhyXMYwEHYiHs="]=a.current})($__dart_deferred_initializers__);