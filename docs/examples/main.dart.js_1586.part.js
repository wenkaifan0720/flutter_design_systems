((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,F,A={cm_:function cm_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cm0:function cm0(){},bm2:function bm2(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bm1:function bm1(){},aRs:function aRs(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OS$=d
_.dv$=e
_.ae$=f
_.a=null},ciQ:function ciQ(d,e,f,g,h,i,j){var _=this
_.cR=d
_.y1=e
_.y2=f
_.cl$=g
_.a2$=h
_.bu$=i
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
kLZ(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h6:x
return new A.bd_(f,new G.Nn(g,h,!0,!0,!0,0,D.b1J(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.Dw,e,x,x,C.p,C.aA,x)},
bd_:function bd_(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
clZ:function clZ(d,e,f){this.f=d
this.d=e
this.a=f}},E,G
B=c[0]
C=c[2]
D=c[324]
F=c[338]
A=a.updateHolder(c[104],A)
E=c[1160]
G=c[314]
A.cm_.prototype={
b8t(d){var x=this.c
return d.NU(this.d,x,x)},
I(d){var x=this
return"SliverGridGeometry("+C.e.aW(B.a(["scrollOffset: "+B.ax(x.a),"crossAxisOffset: "+B.ax(x.b),"mainAxisExtent: "+B.ax(x.c),"crossAxisExtent: "+B.ax(x.d)],y.x),", ")+")"}}
A.cm0.prototype={}
A.bm2.prototype={
ayt(d){var x=this.b
return x>1e-10?this.a*C.i.jM(d,x):0},
ays(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.f1(d/x)-1)
return 0},
bA3(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
ZN(d){var x=this,w=x.a,v=C.q.ad(d,w)
return new A.cm_(C.q.jM(d,w)*x.b,x.bA3(v*x.c),x.d,x.e)},
arf(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jM(d-1,this.a)+1)-(x-this.d)}}
A.bm1.prototype={}
A.aRs.prototype={
I(d){return"crossAxisOffset="+B.ax(this.w)+"; "+this.bdC(0)}}
A.ciQ.prototype={
eU(d){if(!(d.b instanceof A.aRs))d.b=new A.aRs(!1,null,null)},
sb9d(d){var x=this
if(x.cR===d)return
if(B.aS(d)!==B.aS(x.cR)||d.jS(x.cR))x.ag()
x.cR=d},
O3(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cR.Qo(a8)
t=u.ayt(w)
s=isFinite(v)?u.ays(v):a7
if(a6.a2$!=null){r=a6.aqM(t)
a6.CI(r,s!=null?a6.aqN(s):0)}else a6.CI(0,0)
q=u.ZN(t)
if(a6.a2$==null)if(!a6.a6x(t,q.a)){p=u.arf(a9.gCH())
a6.dy=D.tM(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.CU()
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
for(;k>=t;--k){i=u.ZN(k)
h=i.c
g=a6.auB(a8.NU(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a2$
h.toString
h.lo(q.b8t(a8))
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
h=B.a8(a6).k("as.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.ZN(k)
e=i.c
a0=a8.NU(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.auA(a0,j)
if(g==null){d=!0
break}}else g.lo(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bu$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.OJ(a8,t,m,o,n)
a4=a6.CD(a8,Math.min(x,o),n)
a5=a6.Fs(a8,o,n)
a6.dy=D.tM(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.CU()}}
A.bd_.prototype={
b_k(d){return new A.clZ(this.to,this.x1,null)}}
A.clZ.prototype={
aK(d){var x=new A.ciQ(this.f,y.v.a(d),B.ar(y.e,y.g),0,null,null,B.aX())
x.aI()
return x},
aZ(d,e){e.sb9d(this.f)},
atd(d,e,f,g,h){var x,w
this.bdD(d,e,f,g,h)
x=this.f.Qo(d)
w=this.d.goI()
w.toString
w=x.arf(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.cm_,A.cm0,A.bm1])
w(A.bm2,A.cm0)
w(A.aRs,D.pP)
w(A.ciQ,D.Ei)
w(A.bd_,D.b3t)
w(A.clZ,D.zu)})()
B.ck(b.typeUniverse,JSON.parse('{"aRs":{"pP":[],"Ts":[],"eV":["D"],"Iy":[],"et":[]},"ciQ":{"Ei":[],"hy":[],"as":["D","pP"],"M":[],"b1":[],"as.1":"pP","as.0":"D"},"bd_":{"j":[],"b":[]},"clZ":{"zu":[],"aZ":[],"b":[]}}'))
var y={x:B.K("p<n>"),g:B.K("D"),z:B.K("on"),t:B.K("aRs"),v:B.K("Tu"),c:B.K("pP"),e:B.K("x")};(function constants(){E.amV=new B.jj(0.4,0,1,1)
E.aoA=new B.L(20,0,20,3)
E.aH0=new B.cx([C.h2,C.M2,C.hF,C.M1],B.K("cx<fu,c_>"))
E.IF=new B.S(5,"scrolledUnder")})()};
(a=>{a["lPm2SMfz/nR1Fkpt0r18bIHne6Q="]=a.current})($__dart_deferred_initializers__);