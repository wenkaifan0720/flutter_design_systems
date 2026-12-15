((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={cUK:function cUK(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cUL:function cUL(){},bLP:function bLP(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bLO:function bLO(){},baZ:function baZ(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.S8$=d
_.dH$=e
_.ae$=f
_.a=null},cRs:function cRs(d,e,f,g,h,i,j){var _=this
_.d9=d
_.y1=e
_.y2=f
_.cw$=g
_.a0$=h
_.bz$=i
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
n6P(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.hy:x
return new A.bAF(f,new G.SW(g,h,!0,!0,!0,0,D.bob(),x),i,C.x,!1,d,x,w,x,!1,x,0,x,x,h,F.HI,e,x,x,C.n,C.aG,x)},
bAF:function bAF(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
cUJ:function cUJ(d,e,f){this.f=d
this.d=e
this.a=f}},E,G,D,F
B=c[0]
C=c[2]
A=a.updateHolder(c[110],A)
E=c[1314]
G=c[342]
D=c[350]
F=c[372]
A.cUK.prototype={
biV(d){var x=this.c
return d.QU(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.aE(B.a(["scrollOffset: "+B.aB(x.a),"crossAxisOffset: "+B.aB(x.b),"mainAxisExtent: "+B.aB(x.c),"crossAxisExtent: "+B.aB(x.d)],y.x),", ")+")"}}
A.cUL.prototype={}
A.bLP.prototype={
aFe(d){var x=this.b
return x>1e-10?this.a*C.i.iL(d,x):0},
aFd(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cb(d/x)-1)
return 0},
bNp(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a2A(d){var x=this,w=x.a,v=C.q.a6(d,w)
return new A.cUK(C.q.iL(d,w)*x.b,x.bNp(v*x.c),x.d,x.e)},
axN(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.iL(d-1,this.a)+1)-(x-this.d)}}
A.bLO.prototype={}
A.baZ.prototype={
N(d){return"crossAxisOffset="+B.aB(this.w)+"; "+this.boh(0)}}
A.cRs.prototype={
eT(d){if(!(d.b instanceof A.baZ))d.b=new A.baZ(!1,null,null)},
sbjI(d){var x=this
if(x.d9===d)return
if(B.b_(d)!==B.b_(x.d9)||d.hm(x.d9))x.af()
x.d9=d},
R7(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.O.prototype.ga5.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.d9.TQ(a8)
t=u.aFe(w)
s=isFinite(v)?u.aFd(v):a7
if(a6.a0$!=null){r=a6.axg(t)
a6.F0(r,s!=null?a6.axh(s):0)}else a6.F0(0,0)
q=u.a2A(t)
if(a6.a0$==null)if(!a6.abc(t,q.a)){p=u.axN(a9.gF_())
a6.dy=D.wx(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Fd()
return}o=q.a
n=o+q.c
m=a6.a0$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.a2A(k)
h=i.c
g=a6.aB9(a8.QU(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a0$
h.toString
h.lE(q.biV(a8))
j=a6.a0$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ai(a6).l("ax.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a2A(k)
e=i.c
a0=a8.QU(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ae$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aB8(a0,j)
if(g==null){d=!0
break}}else g.lE(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bz$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.RZ(a8,t,m,o,n)
a4=a6.EV(a8,Math.min(x,o),n)
a5=a6.HR(a8,o,n)
a6.dy=D.wx(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Fd()}}
A.bAF.prototype={
b9n(d){return new A.cUJ(this.to,this.x1,null)}}
A.cUJ.prototype={
aJ(d){var x=new A.cRs(this.f,y.v.a(d),B.ay(y.e,y.g),0,null,null,B.aS())
x.aI()
return x},
aY(d,e){e.sbjI(this.f)},
azG(d,e,f,g,h){var x,w
this.boi(d,e,f,g,h)
x=this.f.TQ(d)
w=this.d.gqg()
w.toString
w=x.axN(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.cUK,A.cUL,A.bLO])
w(A.bLP,A.cUL)
w(A.baZ,D.t3)
w(A.cRs,D.Io)
w(A.bAF,D.bqb)
w(A.cUJ,D.D0)})()
B.ct(b.typeUniverse,JSON.parse('{"baZ":{"t3":[],"ZB":[],"f6":["I"],"Nk":[],"eO":[]},"cRs":{"Io":[],"iz":[],"ax":["I","t3"],"O":[],"aZ":[],"ax.1":"t3","ax.0":"I"},"bAF":{"j":[],"b":[]},"cUJ":{"D0":[],"aT":[],"b":[]}}'))
var y={x:B.L("o<m>"),g:B.L("I"),z:B.L("qq"),t:B.L("baZ"),v:B.L("ZC"),c:B.L("t3"),e:B.L("x")};(function constants(){E.au4=new B.kq(0.4,0,1,1)
E.a5M=new B.ag(16,0,4,0)
E.avV=new B.K(20,0,20,3)
E.aPa=new B.cj([C.ik,C.QZ,C.jk,C.QY],B.L("cj<fY,cp>"))
E.Nr=new B.V(5,"scrolledUnder")})()};
(a=>{a["sFyXGkdIpljx2jQYoDVEutusqYc="]=a.current})($__dart_deferred_initializers__);