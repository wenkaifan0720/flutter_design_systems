((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={ckE:function ckE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},ckF:function ckF(){},blh:function blh(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},blg:function blg(){},aR3:function aR3(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OH$=d
_.dv$=e
_.ae$=f
_.a=null},cht:function cht(d,e,f,g,h,i,j){var _=this
_.cR=d
_.y1=e
_.y2=f
_.cl$=g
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
kEr(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h7:x
return new A.bcw(f,new G.N6(g,h,!0,!0,!0,0,D.b1g(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.DB,e,x,x,C.o,C.aB,x)},
bcw:function bcw(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
ckD:function ckD(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[101],A)
E=c[1136]
D=c[313]
F=c[327]
G=c[304]
A.ckE.prototype={
b7d(d){var x=this.c
return d.NL(this.d,x,x)},
I(d){var x=this
return"SliverGridGeometry("+C.e.aT(B.a(["scrollOffset: "+B.ax(x.a),"crossAxisOffset: "+B.ax(x.b),"mainAxisExtent: "+B.ax(x.c),"crossAxisExtent: "+B.ax(x.d)],y.x),", ")+")"}}
A.ckF.prototype={}
A.blh.prototype={
ax6(d){var x=this.b
return x>1e-10?this.a*C.i.jV(d,x):0},
ax5(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.f0(d/x)-1)
return 0},
byy(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Zo(d){var x=this,w=x.a,v=C.q.ab(d,w)
return new A.ckE(C.q.jV(d,w)*x.b,x.byy(v*x.c),x.d,x.e)},
aql(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jV(d-1,this.a)+1)-(x-this.d)}}
A.blg.prototype={}
A.aR3.prototype={
I(d){return"crossAxisOffset="+B.ax(this.w)+"; "+this.bcq(0)}}
A.cht.prototype={
f_(d){if(!(d.b instanceof A.aR3))d.b=new A.aR3(!1,null,null)},
sb7Z(d){var x=this
if(x.cR===d)return
if(B.aT(d)!==B.aT(x.cR)||d.kf(x.cR))x.af()
x.cR=d},
NV(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga5.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cR.Q7(a8)
t=u.ax6(w)
s=isFinite(v)?u.ax5(v):a7
if(a6.a3$!=null){r=a6.apU(t)
a6.Cy(r,s!=null?a6.apV(s):0)}else a6.Cy(0,0)
q=u.Zo(t)
if(a6.a3$==null)if(!a6.a5X(t,q.a)){p=u.aql(a9.gCx())
a6.dy=D.tG(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.CI()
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
for(;k>=t;--k){i=u.Zo(k)
h=i.c
g=a6.atl(a8.NL(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.lt(q.b7d(a8))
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
h=B.a8(a6).k("as.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.Zo(k)
e=i.c
a0=a8.NL(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.atk(a0,j)
if(g==null){d=!0
break}}else g.lt(a0)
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
a3=d?n:a9.Oy(a8,t,m,o,n)
a4=a6.Cu(a8,Math.min(x,o),n)
a5=a6.Fg(a8,o,n)
a6.dy=D.tG(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.CI()}}
A.bcw.prototype={
aYN(d){return new A.ckD(this.to,this.x1,null)}}
A.ckD.prototype={
aJ(d){var x=new A.cht(this.f,y.v.a(d),B.ap(y.e,y.g),0,null,null,B.aX())
x.aI()
return x},
b_(d,e){e.sb7Z(this.f)},
asl(d,e,f,g,h){var x,w
this.bcr(d,e,f,g,h)
x=this.f.Q7(d)
w=this.d.goE()
w.toString
w=x.aql(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.Z,[A.ckE,A.ckF,A.blg])
w(A.blh,A.ckF)
w(A.aR3,D.pI)
w(A.cht,D.Eb)
w(A.bcw,D.b2V)
w(A.ckD,D.zi)})()
B.cr(b.typeUniverse,JSON.parse('{"aR3":{"pI":[],"T_":[],"eU":["D"],"Is":[],"ev":[]},"cht":{"Eb":[],"hw":[],"as":["D","pI"],"M":[],"b1":[],"as.1":"pI","as.0":"D"},"bcw":{"j":[],"b":[]},"ckD":{"zi":[],"aZ":[],"b":[]}}'))
var y={x:B.I("p<n>"),g:B.I("D"),z:B.I("ol"),t:B.I("aR3"),v:B.I("T1"),c:B.I("pI"),e:B.I("x")};(function constants(){E.amI=new B.je(0.4,0,1,1)
E.aGT=new B.cg([C.h3,C.M1,C.hF,C.M0],B.I("cg<fs,c4>"))
E.IE=new B.T(5,"scrolledUnder")})()};
(a=>{a["qBkfNhGm/81UJy9OU0B1Fi39GmE="]=a.current})($__dart_deferred_initializers__);