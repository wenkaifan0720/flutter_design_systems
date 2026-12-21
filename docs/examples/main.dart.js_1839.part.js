((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={d3N:function d3N(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},d3O:function d3O(){},bUe:function bUe(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bUd:function bUd(){},bhS:function bhS(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.U_$=d
_.du$=e
_.ad$=f
_.a=null},d0z:function d0z(d,e,f,g,h,i,j){var _=this
_.dl=d
_.y1=e
_.y2=f
_.cs$=g
_.a_$=h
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
nZT(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hM:x
return new A.bIk(f,new G.VJ(g,h,!0,!0,!0,0,D.bvE(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.Iu,e,x,x,C.m,C.aI,x)},
bIk:function bIk(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
d3M:function d3M(d,e,f){this.f=d
this.d=e
this.a=f}},E,G,D,F
B=c[0]
C=c[2]
A=a.updateHolder(c[111],A)
E=c[1339]
G=c[348]
D=c[351]
F=c[369]
A.d3N.prototype={
boL(d){var x=this.c
return d.SM(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.aD(B.a(["scrollOffset: "+B.aD(x.a),"crossAxisOffset: "+B.aD(x.b),"mainAxisExtent: "+B.aD(x.c),"crossAxisExtent: "+B.aD(x.d)],y.x),", ")+")"}}
A.d3O.prototype={}
A.bUe.prototype={
aIQ(d){var x=this.b
return x>1e-10?this.a*C.i.iN(d,x):0},
aIP(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cd(d/x)-1)
return 0},
bUv(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a4M(d){var x=this,w=x.a,v=C.q.a5(d,w)
return new A.d3N(C.q.iN(d,w)*x.b,x.bUv(v*x.c),x.d,x.e)},
aB3(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iN(d-1,this.a)+1)-(x-this.d)}}
A.bUd.prototype={}
A.bhS.prototype={
N(d){return"crossAxisOffset="+B.aD(this.w)+"; "+this.buu(0)}}
A.d0z.prototype={
eu(d){if(!(d.b instanceof A.bhS))d.b=new A.bhS(!1,null,null)},
sbpA(d){var x=this
if(x.dl===d)return
if(B.b2(d)!==B.b2(x.dl)||d.ho(x.dl))x.af()
x.dl=d},
T1(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
by(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.P.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dl.VN(a8)
t=u.aIQ(w)
s=isFinite(v)?u.aIP(v):a7
if(a6.a_$!=null){r=a6.aAy(t)
a6.G7(r,s!=null?a6.aAz(s):0)}else a6.G7(0,0)
q=u.a4M(t)
if(a6.a_$==null)if(!a6.adJ(t,q.a)){p=u.aB3(a9.gG5())
a6.dy=D.xF(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Gn()
return}o=q.a
n=o+q.c
m=a6.a_$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a4M(k)
h=i.c
g=a6.aEt(a8.SM(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a_$
h.toString
h.lW(q.boL(a8))
j=a6.a_$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.an(a6).l("ax.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a4M(k)
e=i.c
a0=a8.SM(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ad$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aEs(a0,j)
if(g==null){d=!0
break}}else g.lW(a0)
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
a3=d?n:a9.TM(a8,t,m,o,n)
a4=a6.G1(a8,Math.min(x,o),n)
a5=a6.Jg(a8,o,n)
a6.dy=D.xF(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Gn()}}
A.bIk.prototype={
beu(d){return new A.d3M(this.to,this.x1,null)}}
A.d3M.prototype={
aL(d){var x=new A.d0z(this.f,y.v.a(d),B.aA(y.e,y.g),0,null,null,B.aU())
x.aK()
return x},
aZ(d,e){e.sbpA(this.f)},
aCZ(d,e,f,g,h){var x,w
this.buv(d,e,f,g,h)
x=this.f.VN(d)
w=this.d.gr4()
w.toString
w=x.aB3(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.d3N,A.d3O,A.bUd])
w(A.bUe,A.d3O)
w(A.bhS,D.tb)
w(A.d0z,D.K1)
w(A.bIk,D.bxG)
w(A.d3M,D.Eo)})()
B.cF(b.typeUniverse,JSON.parse('{"bhS":{"tb":[],"a1y":[],"f6":["I"],"PC":[],"eO":[]},"d0z":{"K1":[],"iZ":[],"ax":["I","tb"],"P":[],"aY":[],"ax.1":"tb","ax.0":"I"},"bIk":{"i":[],"b":[]},"d3M":{"Eo":[],"aV":[],"b":[]}}'))
var y={x:B.L("o<l>"),g:B.L("I"),z:B.L("ra"),t:B.L("bhS"),v:B.L("a1z"),c:B.L("tb"),e:B.L("x")};(function constants(){E.awT=new B.l4(0.4,0,1,1)
E.Sl=new B.ak(16,0,4,0)
E.ayK=new B.K(20,0,20,3)
E.aSa=new B.cr([C.j2,C.S6,C.jY,C.S5],B.L("cr<hd,cP>"))
E.Os=new B.Z(5,"scrolledUnder")})()};
(a=>{a["j4dcdDma5+mvMfUfRWjv5HyHgJo="]=a.current})($__dart_deferred_initializers__);