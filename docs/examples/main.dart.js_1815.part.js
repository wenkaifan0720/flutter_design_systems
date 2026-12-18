((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={d0U:function d0U(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},d0V:function d0V(){},bR8:function bR8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bR7:function bR7(){},bf5:function bf5(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.ST$=d
_.dm$=e
_.ad$=f
_.a=null},cYA:function cYA(d,e,f,g,h,i,j){var _=this
_.da=d
_.y1=e
_.y2=f
_.cq$=g
_.Z$=h
_.bb$=i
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
nAu(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hw:x
return new A.bFs(f,new G.U0(g,h,!0,!0,!0,0,D.bsV(),x),i,C.y,!1,d,x,w,x,!1,x,0,x,x,h,F.Ia,e,x,x,C.m,C.aH,x)},
bFs:function bFs(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
d0T:function d0T(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[112],A)
E=c[1368]
D=c[360]
F=c[382]
G=c[351]
A.d0U.prototype={
bm1(d){var x=this.c
return d.RF(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.aD(B.a(["scrollOffset: "+B.aC(x.a),"crossAxisOffset: "+B.aC(x.b),"mainAxisExtent: "+B.aC(x.c),"crossAxisExtent: "+B.aC(x.d)],y.x),", ")+")"}}
A.d0V.prototype={}
A.bR8.prototype={
aH1(d){var x=this.b
return x>1e-10?this.a*C.i.iF(d,x):0},
aH0(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cd(d/x)-1)
return 0},
bRj(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a3t(d){var x=this,w=x.a,v=C.q.a5(d,w)
return new A.d0U(C.q.iF(d,w)*x.b,x.bRj(v*x.c),x.d,x.e)},
azl(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iF(d-1,this.a)+1)-(x-this.d)}}
A.bR7.prototype={}
A.bf5.prototype={
N(d){return"crossAxisOffset="+B.aC(this.w)+"; "+this.brC(0)}}
A.cYA.prototype={
ex(d){if(!(d.b instanceof A.bf5))d.b=new A.bf5(!1,null,null)},
sbmR(d){var x=this
if(x.da===d)return
if(B.b0(d)!==B.b0(x.da)||d.hf(x.da))x.af()
x.da=d},
RV(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bA(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.O.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.da.UD(a8)
t=u.aH1(w)
s=isFinite(v)?u.aH0(v):a7
if(a6.Z$!=null){r=a6.ayR(t)
a6.Fj(r,s!=null?a6.ayS(s):0)}else a6.Fj(0,0)
q=u.a3t(t)
if(a6.Z$==null)if(!a6.acf(t,q.a)){p=u.azl(a9.gFi())
a6.dy=D.xa(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Fx()
return}o=q.a
n=o+q.c
m=a6.Z$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a3t(k)
h=i.c
g=a6.aCI(a8.RF(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.Z$
h.toString
h.lJ(q.bm1(a8))
j=a6.Z$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ah(a6).l("ax.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a3t(k)
e=i.c
a0=a8.RF(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ad$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aCH(a0,j)
if(g==null){d=!0
break}}else g.lJ(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bb$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.SF(a8,t,m,o,n)
a4=a6.Fe(a8,Math.min(x,o),n)
a5=a6.Ik(a8,o,n)
a6.dy=D.xa(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Fx()}}
A.bFs.prototype={
bc1(d){return new A.d0T(this.to,this.x1,null)}}
A.d0T.prototype={
aJ(d){var x=new A.cYA(this.f,y.v.a(d),B.az(y.e,y.g),0,null,null,B.aR())
x.aI()
return x},
b_(d,e){e.sbmR(this.f)},
aBe(d,e,f,g,h){var x,w
this.brD(d,e,f,g,h)
x=this.f.UD(d)
w=this.d.gqv()
w.toString
w=x.azl(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.d0U,A.d0V,A.bR7])
w(A.bR8,A.d0V)
w(A.bf5,D.rR)
w(A.cYA,D.J9)
w(A.bFs,D.buW)
w(A.d0T,D.DF)})()
B.cz(b.typeUniverse,JSON.parse('{"bf5":{"rR":[],"a0_":[],"f1":["I"],"On":[],"eL":[]},"cYA":{"J9":[],"iO":[],"ax":["I","rR"],"O":[],"aY":[],"ax.1":"rR","ax.0":"I"},"bFs":{"i":[],"b":[]},"d0T":{"DF":[],"aT":[],"b":[]}}'))
var y={x:B.L("o<l>"),g:B.L("I"),z:B.L("qJ"),t:B.L("bf5"),v:B.L("a00"),c:B.L("rR"),e:B.L("x")};(function constants(){E.aw6=new B.kM(0.4,0,1,1)
E.a72=new B.af(16,0,4,0)
E.axV=new B.K(20,0,20,3)
E.aRf=new B.cl([C.iF,C.RO,C.jK,C.RN],B.L("cl<h_,cv>"))
E.O6=new B.V(5,"scrolledUnder")})()};
(a=>{a["MoZhCW654AIYzqpINXNe+oHVxaQ="]=a.current})($__dart_deferred_initializers__);