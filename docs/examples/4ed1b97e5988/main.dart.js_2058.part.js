((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={diu:function diu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},div:function div(){},c3i:function c3i(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},dis:function dis(){},bpI:function bpI(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.WT$=d
_.dE$=e
_.ad$=f
_.a=null},dfb:function dfb(d,e,f,g,h,i,j){var _=this
_.dw=d
_.y1=e
_.y2=f
_.ct$=g
_.a3$=h
_.bh$=i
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
_.dx=$},bfy:function bfy(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},dir:function dir(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[132],A)
D=c[388]
A.diu.prototype={
bBP(d){var x=this.c
return d.VE(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.an(B.a(["scrollOffset: "+B.aJ(x.a),"crossAxisOffset: "+B.aJ(x.b),"mainAxisExtent: "+B.aJ(x.c),"crossAxisExtent: "+B.aJ(x.d)],y.x),", ")+")"}}
A.div.prototype={}
A.c3i.prototype={
aRf(d){var x=this.b
return x>1e-10?this.a*C.h.iz(d,x):0},
aRe(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.h.ca(d/x)-1)
return 0},
ca1(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a9c(d){var x=this,w=x.a,v=C.p.a7(d,w)
return new A.diu(C.p.iz(d,w)*x.b,x.ca1(v*x.c),x.d,x.e)},
aIQ(d){var x
if(d===0)return 0
x=this.b
return x*(C.p.iz(d-1,this.a)+1)-(x-this.d)}}
A.dis.prototype={}
A.bpI.prototype={
N(d){return"crossAxisOffset="+B.aJ(this.w)+"; "+this.bI_(0)}}
A.dfb.prototype={
eB(d){if(!(d.b instanceof A.bpI))d.b=new A.bpI(!1,null,null)},
sbCI(d){var x=this
if(x.dw===d)return
if(B.b7(d)!==B.b7(x.dw)||d.fY(x.dw))x.ae()
x.dw=d},
VV(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bx(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.P.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dw.YY(a8)
t=u.aRf(w)
s=isFinite(v)?u.aRe(v):a7
if(a6.a3$!=null){r=a6.aIl(t)
a6.HQ(r,s!=null?a6.aIm(s):0)}else a6.HQ(0,0)
q=u.a9c(t)
if(a6.a3$==null)if(!a6.ajx(t,q.a)){p=u.aIQ(a9.gHP())
a6.dy=D.z_(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.I4()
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
for(;k>=t;--k){i=u.a9c(k)
h=i.c
g=a6.aMj(a8.VE(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.lQ(q.bBP(a8))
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
h=B.as(a6).m("aB.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a9c(k)
e=i.c
a0=a8.VE(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ad$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aMi(a0,j)
if(g==null){d=!0
break}}else g.lQ(a0)
a1=g.b
a1.toString
m.a(a1)
a2=i.a
a1.a=a2
a1.w=i.b
n=Math.max(n,a2+e);++k
j=g}m=a6.bh$
m.toString
m=m.b
m.toString
m=l.a(m).b
m.toString
a3=d?n:a9.WF(a8,t,m,o,n)
a4=a6.HK(a8,Math.min(x,o),n)
a5=a6.Lb(a8,o,n)
a6.dy=D.z_(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.I4()}}
A.bfy.prototype={
bqV(d){return new A.dir(this.to,this.x1,null)}}
A.dir.prototype={
aI(d){var x,w=null
y.v.a(d)
x=new B.aw(w,y.F)
x.ao(w,y.d)
x=new A.dfb(this.f,d,B.av(y.e,y.g),0,w,w,x)
x.aH()
return x},
aZ(d,e){e.sbCI(this.f)},
aKK(d,e,f,g,h){var x,w
this.bI0(d,e,f,g,h)
x=this.f.YY(d)
w=this.d.gt6()
w.toString
w=x.aIQ(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.diu,A.div,A.dis])
w(A.c3i,A.div)
w(A.bpI,D.uh)
w(A.dfb,D.Mn)
w(A.bfy,D.bGA)
w(A.dir,D.FZ)})()
B.cv(b.typeUniverse,JSON.parse('{"bpI":{"uh":[],"a5D":[],"ff":["H"],"So":[],"eQ":[]},"dfb":{"Mn":[],"jo":[],"aB":["H","uh"],"P":[],"aU":[],"aB.1":"uh","aB.0":"H"},"bfy":{"i":[],"b":[]},"dir":{"FZ":[],"aR":[],"b":[]}}'))
var y={d:B.M("cG"),x:B.M("o<m>"),F:B.M("aw<cG>"),g:B.M("H"),z:B.M("tf"),t:B.M("bpI"),v:B.M("a5E"),c:B.M("uh"),e:B.M("w")}};
(a=>{a["jH9Y1R+BFSAmC2eAO5E86DfqrIE="]=a.current})($__dart_deferred_initializers__);