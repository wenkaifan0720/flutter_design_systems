((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={cg7:function cg7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cg8:function cg8(){},bhW:function bhW(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},bhV:function bhV(){},aOn:function aOn(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OJ$=d
_.dq$=e
_.ac$=f
_.a=null},ccV:function ccV(d,e,f,g,h,i,j){var _=this
_.d6=d
_.y1=e
_.y2=f
_.cn$=g
_.a3$=h
_.bw$=i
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
kjM(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h6:x
return new A.b95(f,new G.Mt(g,h,!0,!0,!0,0,D.aZm(),x),i,C.x,!1,d,x,w,x,!1,x,0,x,x,h,F.CM,e,x,x,C.p,C.aw,x)},
b95:function b95(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
cg6:function cg6(d,e,f){this.f=d
this.d=e
this.a=f}},E,D,F,G
B=c[0]
C=c[2]
A=a.updateHolder(c[96],A)
E=c[1110]
D=c[313]
F=c[327]
G=c[304]
A.cg7.prototype={
b6Y(d){var x=this.c
return d.NI(this.d,x,x)},
G(d){var x=this
return"SliverGridGeometry("+C.d.aT(B.a(["scrollOffset: "+B.at(x.a),"crossAxisOffset: "+B.at(x.b),"mainAxisExtent: "+B.at(x.c),"crossAxisExtent: "+B.at(x.d)],y.x),", ")+")"}}
A.cg8.prototype={}
A.bhW.prototype={
axj(d){var x=this.b
return x>1e-10?this.a*C.i.jE(d,x):0},
axi(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.eU(d/x)-1)
return 0},
byj(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Zy(d){var x=this,w=x.a,v=C.q.ab(d,w)
return new A.cg7(C.q.jE(d,w)*x.b,x.byj(v*x.c),x.d,x.e)},
aqy(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jE(d-1,this.a)+1)-(x-this.d)}}
A.bhV.prototype={}
A.aOn.prototype={
G(d){return"crossAxisOffset="+B.at(this.w)+"; "+this.bcl(0)}}
A.ccV.prototype={
eW(d){if(!(d.b instanceof A.aOn))d.b=new A.aOn(!1,null,null)},
sb7I(d){var x=this
if(x.d6===d)return
if(B.aR(d)!==B.aR(x.d6)||d.kh(x.d6))x.ae()
x.d6=d},
NS(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bE(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.d6.Qd(a8)
t=u.axj(w)
s=isFinite(v)?u.axi(v):a7
if(a6.a3$!=null){r=a6.aq4(t)
a6.Cn(r,s!=null?a6.aq5(s):0)}else a6.Cn(0,0)
q=u.Zy(t)
if(a6.a3$==null)if(!a6.a62(t,q.a)){p=u.aqy(a9.gCl())
a6.dy=D.to(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.Cx()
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
for(;k>=t;--k){i=u.Zy(k)
h=i.c
g=a6.atv(a8.NI(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.l7(q.b6Y(a8))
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
h=B.a5(a6).k("as.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.Zy(k)
e=i.c
a0=a8.NI(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ac$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.atu(a0,j)
if(g==null){d=!0
break}}else g.l7(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bw$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.Ow(a8,t,m,o,n)
a4=a6.Ci(a8,Math.min(x,o),n)
a5=a6.F7(a8,o,n)
a6.dy=D.to(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.Cx()}}
A.b95.prototype={
aYp(d){return new A.cg6(this.to,this.x1,null)}}
A.cg6.prototype={
aI(d){var x=new A.ccV(this.f,y.v.a(d),B.ap(y.e,y.g),0,null,null,B.aT())
x.aH()
return x},
aW(d,e){e.sb7I(this.f)},
asu(d,e,f,g,h){var x,w
this.bcm(d,e,f,g,h)
x=this.f.Qd(d)
w=this.d.gon()
w.toString
w=x.aqy(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.U,[A.cg7,A.cg8,A.bhV])
w(A.bhW,A.cg8)
w(A.aOn,D.pA)
w(A.ccV,D.DF)
w(A.b95,D.b_Y)
w(A.cg6,D.yT)})()
B.ck(b.typeUniverse,JSON.parse('{"aOn":{"pA":[],"S9":[],"eW":["C"],"HO":[],"eq":[]},"ccV":{"DF":[],"hm":[],"as":["C","pA"],"M":[],"b_":[],"as.1":"pA","as.0":"C"},"b95":{"j":[],"b":[]},"cg6":{"yT":[],"aY":[],"b":[]}}'))
var y={x:B.H("o<n>"),g:B.H("C"),z:B.H("oW"),t:B.H("aOn"),v:B.H("Sb"),c:B.H("pA"),e:B.H("x")};(function constants(){E.ajT=new B.k5(0.4,0,1,1)
E.aDO=new B.ct([C.fQ,C.KD,C.hj,C.KC],B.H("ct<ft,c0>"))
E.Hy=new B.V(5,"scrolledUnder")})()};
(a=>{a["YbVCpm4yZ/nsZWwKnbaOMgIgGUY="]=a.current})($__dart_deferred_initializers__);