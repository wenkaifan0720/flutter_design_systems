((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,F,A={cn1:function cn1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cn2:function cn2(){},bmW:function bmW(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bmV:function bmV(){},aS7:function aS7(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OX$=d
_.dq$=e
_.a8$=f
_.a=null},cjU:function cjU(d,e,f,g,h,i,j){var _=this
_.cZ=d
_.y1=e
_.y2=f
_.ci$=g
_.X$=h
_.br$=i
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
kQx(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h8:x
return new A.bdR(f,new G.NG(g,h,!0,!0,!0,0,D.b2w(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.DD,e,x,x,C.o,C.aB,x)},
bdR:function bdR(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
cn0:function cn0(d,e,f){this.f=d
this.d=e
this.a=f}},E,G
B=c[0]
C=c[2]
D=c[325]
F=c[339]
A=a.updateHolder(c[104],A)
E=c[1163]
G=c[315]
A.cn1.prototype={
b8D(d){var x=this.c
return d.NZ(this.d,x,x)},
I(d){var x=this
return"SliverGridGeometry("+C.e.aU(B.a(["scrollOffset: "+B.ay(x.a),"crossAxisOffset: "+B.ay(x.b),"mainAxisExtent: "+B.ay(x.c),"crossAxisExtent: "+B.ay(x.d)],y.x),", ")+")"}}
A.cn2.prototype={}
A.bmW.prototype={
ayN(d){var x=this.b
return x>1e-10?this.a*C.i.jO(d,x):0},
ayM(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.f4(d/x)-1)
return 0},
bAz(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
ZT(d){var x=this,w=x.a,v=C.q.ab(d,w)
return new A.cn1(C.q.jO(d,w)*x.b,x.bAz(v*x.c),x.d,x.e)},
arA(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jO(d-1,this.a)+1)-(x-this.d)}}
A.bmV.prototype={}
A.aS7.prototype={
I(d){return"crossAxisOffset="+B.ay(this.w)+"; "+this.bdM(0)}}
A.cjU.prototype={
eJ(d){if(!(d.b instanceof A.aS7))d.b=new A.aS7(!1,null,null)},
sb9n(d){var x=this
if(x.cZ===d)return
if(B.aS(d)!==B.aS(x.cZ)||d.jV(x.cZ))x.ad()
x.cZ=d},
O8(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bE(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.L.prototype.ga1.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cZ.Qu(a8)
t=u.ayN(w)
s=isFinite(v)?u.ayM(v):a7
if(a6.X$!=null){r=a6.ar6(t)
a6.CP(r,s!=null?a6.ar7(s):0)}else a6.CP(0,0)
q=u.ZT(t)
if(a6.X$==null)if(!a6.a6H(t,q.a)){p=u.arA(a9.gCO())
a6.dy=D.tU(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.D1()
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
for(;k>=t;--k){i=u.ZT(k)
h=i.c
g=a6.auT(a8.NZ(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.X$
h.toString
h.lo(q.b8D(a8))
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
h=B.a6(a6).k("al.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.ZT(k)
e=i.c
a0=a8.NZ(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).a8$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.auS(a0,j)
if(g==null){d=!0
break}}else g.lo(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.br$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.OO(a8,t,m,o,n)
a4=a6.CK(a8,Math.min(x,o),n)
a5=a6.Fw(a8,o,n)
a6.dy=D.tU(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.D1()}}
A.bdR.prototype={
b_v(d){return new A.cn0(this.to,this.x1,null)}}
A.cn0.prototype={
aE(d){var x=new A.cjU(this.f,y.v.a(d),B.as(y.e,y.g),0,null,null,B.aV())
x.aD()
return x},
aW(d,e){e.sb9n(this.f)},
atw(d,e,f,g,h){var x,w
this.bdN(d,e,f,g,h)
x=this.f.Qu(d)
w=this.d.goK()
w.toString
w=x.arA(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.cn1,A.cn2,A.bmV])
w(A.bmW,A.cn2)
w(A.aS7,D.pU)
w(A.cjU,D.Eq)
w(A.bdR,D.b4h)
w(A.cn0,D.zF)})()
B.cl(b.typeUniverse,JSON.parse('{"aS7":{"pU":[],"TV":[],"eM":["C"],"IJ":[],"eq":[]},"cjU":{"Eq":[],"hA":[],"al":["C","pU"],"L":[],"b_":[],"al.1":"pU","al.0":"C"},"bdR":{"j":[],"b":[]},"cn0":{"zF":[],"aY":[],"b":[]}}'))
var y={x:B.K("p<o>"),g:B.K("C"),z:B.K("ot"),t:B.K("aS7"),v:B.K("TX"),c:B.K("pU"),e:B.K("x")};(function constants(){E.an2=new B.jl(0.4,0,1,1)
E.aoI=new B.M(20,0,20,3)
E.aH6=new B.cx([C.h4,C.Mb,C.hI,C.Ma],B.K("cx<ft,bY>"))
E.IN=new B.S(5,"scrolledUnder")})()};
(a=>{a["AjcTQlZWIbl5/ao4th5N2hDjrQI="]=a.current})($__dart_deferred_initializers__);