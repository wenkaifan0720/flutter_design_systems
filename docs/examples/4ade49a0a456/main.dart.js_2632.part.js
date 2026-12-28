((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={eQk:function eQk(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},eQl:function eQl(){},d4w:function d4w(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},eQi:function eQi(){},cbO:function cbO(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.a5x$=d
_.ef$=e
_.ar$=f
_.a=null},eMy:function eMy(d,e,f,g,h,i,j){var _=this
_.dg=d
_.y1=e
_.y2=f
_.cU$=g
_.ac$=h
_.bQ$=i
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
_.dx=$},bY5:function bY5(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},eQh:function eQh(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[159],A)
D=c[462]
A.eQk.prototype={
caz(d){var x=this.c
return d.a43(this.d,x,x)},
Y(d){var x=this
return"SliverGridGeometry("+C.d.af(B.a(["scrollOffset: "+B.aS(x.a),"crossAxisOffset: "+B.aS(x.b),"mainAxisExtent: "+B.aS(x.c),"crossAxisExtent: "+B.aS(x.d)],y.x),", ")+")"}}
A.eQl.prototype={}
A.d4w.prototype={
bbQ(d){var x=this.b
return x>1e-10?this.a*C.i.fK(d,x):0},
bbP(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.cB(d/x)-1)
return 0},
cWy(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
ami(d){var x=this,w=x.a,v=C.v.a6(d,w)
return new A.eQk(C.v.fK(d,w)*x.b,x.cWy(v*x.c),x.d,x.e)},
b2S(d){var x
if(d===0)return 0
x=this.b
return x*(C.v.fK(d-1,this.a)+1)-(x-this.d)}}
A.eQi.prototype={}
A.cbO.prototype={
Y(d){return"crossAxisOffset="+B.aS(this.w)+"; "+this.cgO(0)}}
A.eMy.prototype={
ff(d){if(!(d.b instanceof A.cbO))d.b=new A.cbO(!1,null,null)},
scb5(d){var x=this
if(x.dg===d)return
if(B.bq(d)!==B.bq(x.dg)||d.h1(x.dg))x.aq()
x.dg=d},
a4m(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bB(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.X.prototype.ga8.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dg.a7P(a8)
t=u.bbQ(w)
s=isFinite(v)?u.bbP(v):a7
if(a6.ac$!=null){r=a6.b2j(t)
a6.P1(r,s!=null?a6.b2k(s):0)}else a6.P1(0,0)
q=u.ami(t)
if(a6.ac$==null)if(!a6.azg(t,q.a)){p=u.b2S(a9.gP0())
a6.dy=D.Al(a7,a7,!1,a7,a7,p,0,0,0,p,a7,a7)
a9.Pc()
return}o=q.a
n=o+q.c
m=a6.ac$
m.toString
m=m.b
m.toString
l=y.c
m=l.a(m).b
m.toString
k=m-1
m=y.t
j=a7
for(;k>=t;--k){i=u.ami(k)
h=i.c
g=a6.b6J(a8.a43(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.ac$
h.toString
h.ld(q.caz(a8))
j=a6.ac$
h=j.b
h.toString
m.a(h)
h.a=o
h.w=q.b}h=j.b
h.toString
h=l.a(h).b
h.toString
k=h+1
h=B.ar(a6).m("aI.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.ami(k)
e=i.c
a0=a8.a43(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ar$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.b6I(a0,j)
if(g==null){d=!0
break}}else g.ld(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bQ$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.a5m(a8,t,m,o,n)
a4=a6.LL(a8,Math.min(x,o),n)
a5=a6.Jp(a8,o,n)
a6.dy=D.Al(a5,a7,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7,a7)
if(a3===n)a9.R8=!0
a9.Pc()}}
A.bY5.prototype={
bZY(d){return new A.eQh(this.to,this.x1,null)}}
A.eQh.prototype={
aI(d){var x,w=null
y.v.a(d)
x=new B.as(w,y.F)
x.ap(w,y.d)
x=new A.eMy(this.f,d,B.ak(y.e,y.g),0,w,w,x)
x.aH()
return x},
b_(d,e){e.scb5(this.f)},
b56(d,e,f,g,h){var x,w
this.cgP(d,e,f,g,h)
x=this.f.a7P(d)
w=this.d.gxM()
w.toString
w=x.b2S(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ah,[A.eQk,A.eQl,A.eQi])
w(A.d4w,A.eQl)
w(A.cbO,D.yS)
w(A.eMy,D.Ty)
w(A.bY5,D.cD_)
w(A.eQh,D.JZ)})()
B.cL(b.typeUniverse,JSON.parse('{"cbO":{"yS":[],"ag1":[],"hn":["G"],"a_b":[],"fQ":[]},"eMy":{"Ty":[],"k_":[],"aI":["G","yS"],"X":[],"aP":[],"aI.1":"yS","aI.0":"G"},"bY5":{"e":[],"b":[]},"eQh":{"JZ":[],"aO":[],"b":[]}}'))
var y={d:B.O("cx"),x:B.O("n<l>"),F:B.O("as<cx>"),g:B.O("G"),z:B.O("vr"),t:B.O("cbO"),v:B.O("ag2"),c:B.O("yS"),e:B.O("v")}};
(a=>{a["yadaPN2hJTl0ZfyxvFjOOZe+Qbo="]=a.current})($__dart_deferred_initializers__);