((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={bTs:function bTs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},bTt:function bTt(){},b_t:function b_t(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},b_s:function b_s(){},azG:function azG(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.LS$=d
_.dr$=e
_.a6$=f
_.a=null},bR4:function bR4(d,e,f,g,h,i,j){var _=this
_.eD=d
_.y1=e
_.y2=f
_.c2$=g
_.X$=h
_.bl$=i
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
j1L(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hb:x
return new A.aSH(f,new G.Gy(g,h,!0,!0,!0,0,D.aJq(),x),i,C.x,!1,d,x,w,x,!1,x,0,x,x,h,F.AJ,e,x,x,C.m,C.at,x)},
aSH:function aSH(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
bTr:function bTr(d,e,f){this.f=d
this.d=e
this.a=f}},E,G,D,F
B=c[0]
C=c[2]
A=a.updateHolder(c[90],A)
E=c[955]
G=c[281]
D=c[290]
F=c[303]
A.bTs.prototype={
aZG(d){var x=this.c
return d.L0(this.d,x,x)},
E(d){var x=this
return"SliverGridGeometry("+C.c.aM(B.a(["scrollOffset: "+B.ap(x.a),"crossAxisOffset: "+B.ap(x.b),"mainAxisExtent: "+B.ap(x.c),"crossAxisExtent: "+B.ap(x.d)],y.x),", ")+")"}}
A.bTt.prototype={}
A.b_t.prototype={
arv(d){var x=this.b
return x>1e-10?this.a*C.i.jd(d,x):0},
aru(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.fm(d/x)-1)
return 0},
bnI(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
VJ(d){var x=this,w=x.a,v=C.p.a8(d,w)
return new A.bTs(C.p.jd(d,w)*x.b,x.bnI(v*x.c),x.d,x.e)},
akY(d){var x
if(d===0)return 0
x=this.b
return x*(C.p.jd(d-1,this.a)+1)-(x-this.d)}}
A.b_s.prototype={}
A.azG.prototype={
E(d){return"crossAxisOffset="+B.ap(this.w)+"; "+this.b46(0)}}
A.bR4.prototype={
eI(d){if(!(d.b instanceof A.azG))d.b=new A.azG(!1,null,null)},
sb_p(d){var x=this
if(x.eD===d)return
if(B.aJ(d)!==B.aJ(x.eD)||d.jt(x.eD))x.a5()
x.eD=d},
La(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bs(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.H.prototype.gY.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.eD.Np(a8)
t=u.arv(w)
s=isFinite(v)?u.aru(v):a7
if(a6.X$!=null){r=a6.akx(t)
a6.Al(r,s!=null?a6.aky(s):0)}else a6.Al(0,0)
q=u.VJ(t)
if(a6.X$==null)if(!a6.a1J(t,q.a)){p=u.akY(a9.gAi())
a6.dy=D.pn(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Au()
return}o=q.a
n=o+q.c
m=a6.X$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.VJ(k)
h=i.c
g=a6.anN(a8.L0(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.X$
h.toString
h.jU(q.aZG(a8))
j=a6.X$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.a0(a6).k("al.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.VJ(k)
e=i.c
a0=a8.L0(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).a6$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.anM(a0,j)
if(g==null){d=!0
break}}else g.jU(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bl$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.LO(a8,t,m,o,n)
a4=a6.Ad(a8,Math.min(x,o),n)
a5=a6.CV(a8,o,n)
a6.dy=D.pn(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Au()}}
A.aSH.prototype={
aQC(d){return new A.bTr(this.to,this.x1,null)}}
A.bTr.prototype={
aA(d){var x=new A.bR4(this.f,y.v.a(d),B.aq(y.e,y.g),0,null,null,B.aO())
x.az()
return x},
aI(d,e){e.sb_p(this.f)},
amz(d,e,f,g,h){var x,w
this.b47(d,e,f,g,h)
x=this.f.Np(d)
w=this.d.gna()
w.toString
w=x.akY(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a_,[A.bTs,A.bTt,A.b_s])
w(A.b_t,A.bTt)
w(A.azG,D.na)
w(A.bR4,D.yY)
w(A.aSH,D.aKE)
w(A.bTr,D.uN)})()
B.bO(b.typeUniverse,JSON.parse('{"azG":{"na":[],"Lr":[],"eB":["w"],"CJ":[],"ea":[]},"bR4":{"yY":[],"fR":[],"al":["w","na"],"H":[],"aU":[],"al.1":"na","al.0":"w"},"aSH":{"k":[],"b":[]},"bTr":{"uN":[],"aQ":[],"b":[]}}'))
var y={x:B.G("o<n>"),g:B.G("w"),z:B.G("pT"),t:B.G("azG"),v:B.G("Lt"),c:B.G("na"),e:B.G("v")};(function constants(){E.abV=new B.jF(0.4,0,1,1)
E.ava=new B.cC([C.fl,C.HK,C.fK,C.HJ],B.G("cC<f1,bE>"))
E.du4=new B.I(0,40)
E.F_=new B.S(5,"scrolledUnder")})()};
(a=>{a["RYci5W9yJU9YZXAEDeU8TNPaWAs="]=a.current})($__dart_deferred_initializers__);