((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,A={dhZ:function dhZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},di_:function di_(){},c35:function c35(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},dhX:function dhX(){},bpw:function bpw(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.WF$=d
_.dD$=e
_.ad$=f
_.a=null},deI:function deI(d,e,f,g,h,i,j){var _=this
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
_.dx=$},bff:function bff(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0){var _=this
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
_.a=a0},dhW:function dhW(d,e,f){this.f=d
this.d=e
this.a=f}},D
B=c[0]
C=c[2]
A=a.updateHolder(c[131],A)
D=c[386]
A.dhZ.prototype={
bAX(d){var x=this.c
return d.Vq(this.d,x,x)},
N(d){var x=this
return"SliverGridGeometry("+C.d.an(B.a(["scrollOffset: "+B.aJ(x.a),"crossAxisOffset: "+B.aJ(x.b),"mainAxisExtent: "+B.aJ(x.c),"crossAxisExtent: "+B.aJ(x.d)],y.x),", ")+")"}}
A.di_.prototype={}
A.c35.prototype={
aQF(d){var x=this.b
return x>1e-10?this.a*C.h.ix(d,x):0},
aQE(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.h.c7(d/x)-1)
return 0},
c8V(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
a8S(d){var x=this,w=x.a,v=C.p.a7(d,w)
return new A.dhZ(C.p.ix(d,w)*x.b,x.c8V(v*x.c),x.d,x.e)},
aIe(d){var x
if(d===0)return 0
x=this.b
return x*(C.p.ix(d-1,this.a)+1)-(x-this.d)}}
A.dhX.prototype={}
A.bpw.prototype={
N(d){return"crossAxisOffset="+B.aJ(this.w)+"; "+this.bH3(0)}}
A.deI.prototype={
eB(d){if(!(d.b instanceof A.bpw))d.b=new A.bpw(!1,null,null)},
sbBQ(d){var x=this
if(x.dw===d)return
if(B.b8(d)!==B.b8(x.dw)||d.fX(x.dw))x.ae()
x.dw=d},
VH(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bw(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.Q.prototype.ga6.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.dw.YH(a8)
t=u.aQF(w)
s=isFinite(v)?u.aQE(v):a7
if(a6.a3$!=null){r=a6.aHJ(t)
a6.HO(r,s!=null?a6.aHK(s):0)}else a6.HO(0,0)
q=u.a8S(t)
if(a6.a3$==null)if(!a6.aj1(t,q.a)){p=u.aIe(a9.gHN())
a6.dy=D.yZ(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.I3()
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
for(;k>=t;--k){i=u.a8S(k)
h=i.c
g=a6.aLJ(a8.Vq(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a3$
h.toString
h.lO(q.bAX(a8))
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
h=B.as(a6).m("aA.1")
f=s!=null
for(;;){if(!(!f||k<=s)){d=!1
break}i=u.a8S(k)
e=i.c
a0=a8.Vq(i.d,e,e)
a1=j.b
a1.toString
g=h.a(a1).ad$
if(g!=null){a1=g.b
a1.toString
a1=l.a(a1).b
a1.toString
a1=a1!==k}else a1=!0
if(a1){g=a6.aLI(a0,j)
if(g==null){d=!0
break}}else g.lO(a0)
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
a3=d?n:a9.Wr(a8,t,m,o,n)
a4=a6.HI(a8,Math.min(x,o),n)
a5=a6.L9(a8,o,n)
a6.dy=D.yZ(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.I3()}}
A.bff.prototype={
bq3(d){return new A.dhW(this.to,this.x1,null)}}
A.dhW.prototype={
aJ(d){var x,w=null
y.v.a(d)
x=new B.ax(w,y.F)
x.aq(w,y.d)
x=new A.deI(this.f,d,B.av(y.e,y.g),0,w,w,x)
x.aH()
return x},
aY(d,e){e.sbBQ(this.f)},
aK8(d,e,f,g,h){var x,w
this.bH4(d,e,f,g,h)
x=this.f.YH(d)
w=this.d.gt8()
w.toString
w=x.aIe(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.dhZ,A.di_,A.dhX])
w(A.c35,A.di_)
w(A.bpw,D.uh)
w(A.deI,D.Mk)
w(A.bff,D.bGm)
w(A.dhW,D.FV)})()
B.cw(b.typeUniverse,JSON.parse('{"bpw":{"uh":[],"a5r":[],"fe":["I"],"Sc":[],"eR":[]},"deI":{"Mk":[],"jm":[],"aA":["I","uh"],"Q":[],"aU":[],"aA.1":"uh","aA.0":"I"},"bff":{"i":[],"b":[]},"dhW":{"FV":[],"aR":[],"b":[]}}'))
var y={d:B.M("cI"),x:B.M("o<m>"),F:B.M("ax<cI>"),g:B.M("I"),z:B.M("te"),t:B.M("bpw"),v:B.M("a5s"),c:B.M("uh"),e:B.M("w")}};
(a=>{a["gW1cA40SQb2LvoBptWG2WN/YPgw="]=a.current})($__dart_deferred_initializers__);