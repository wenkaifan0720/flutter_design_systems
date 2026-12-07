((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,D,F,A={cmh:function cmh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cmi:function cmi(){},blZ:function blZ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},blY:function blY(){},aRw:function aRw(d,e,f){var _=this
_.b=_.w=null
_.c=!1
_.OJ$=d
_.dv$=e
_.ae$=f
_.a=null},cj4:function cj4(d,e,f,g,h,i,j){var _=this
_.cS=d
_.y1=e
_.y2=f
_.ck$=g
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
kLm(d,e,f,g,h,i){var x=null,w=d==null
w=w?F.h6:x
return new A.bd_(f,new G.Nn(g,h,!0,!0,!0,0,D.b1M(),x),i,C.w,!1,d,x,w,x,!1,x,0,x,x,h,F.DA,e,x,x,C.p,C.au,x)},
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
cmg:function cmg(d,e,f){this.f=d
this.d=e
this.a=f}},E,G
B=c[0]
C=c[2]
D=c[320]
F=c[334]
A=a.updateHolder(c[101],A)
E=c[1171]
G=c[310]
A.cmh.prototype={
b7Q(d){var x=this.c
return d.NL(this.d,x,x)},
I(d){var x=this
return"SliverGridGeometry("+C.e.aW(B.a(["scrollOffset: "+B.ax(x.a),"crossAxisOffset: "+B.ax(x.b),"mainAxisExtent: "+B.ax(x.c),"crossAxisExtent: "+B.ax(x.d)],y.x),", ")+")"}}
A.cmi.prototype={}
A.blZ.prototype={
axL(d){var x=this.b
return x>1e-10?this.a*C.i.jR(d,x):0},
axK(d){var x=this.b
if(x>0)return Math.max(0,this.a*C.i.f2(d/x)-1)
return 0},
bzq(d){var x,w,v=this
if(v.f){x=v.c
w=v.e
return v.a*x-d-w-(x-w)}return d},
Zv(d){var x=this,w=x.a,v=C.q.ad(d,w)
return new A.cmh(C.q.jR(d,w)*x.b,x.bzq(v*x.c),x.d,x.e)},
aqR(d){var x
if(d===0)return 0
x=this.b
return x*(C.q.jR(d-1,this.a)+1)-(x-this.d)}}
A.blY.prototype={}
A.aRw.prototype={
I(d){return"crossAxisOffset="+B.ax(this.w)+"; "+this.bd0(0)}}
A.cj4.prototype={
eR(d){if(!(d.b instanceof A.aRw))d.b=new A.aRw(!1,null,null)},
sb8B(d){var x=this
if(x.cS===d)return
if(B.aS(d)!==B.aS(x.cS)||d.k5(x.cS))x.ag()
x.cS=d},
NV(d){var x=d.b
x.toString
x=y.t.a(x).w
x.toString
return x},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=y.z.a(B.M.prototype.ga4.call(a6)),a9=a6.y1
a9.R8=!1
x=a8.d
w=x+a8.z
v=w+a8.Q
u=a6.cS.Qf(a8)
t=u.axL(w)
s=isFinite(v)?u.axK(v):a7
if(a6.a2$!=null){r=a6.aqo(t)
a6.CD(r,s!=null?a6.aqp(s):0)}else a6.CD(0,0)
q=u.Zv(t)
if(a6.a2$==null)if(!a6.a6f(t,q.a)){p=u.aqR(a9.gCC())
a6.dy=D.tJ(a7,!1,a7,a7,p,0,0,0,p,a7)
a9.CO()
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
for(;k>=t;--k){i=u.Zv(k)
h=i.c
g=a6.atR(a8.NL(i.d,h,h))
f=g.b
f.toString
m.a(f)
e=i.a
f.a=e
f.w=i.b
if(j==null)j=g
n=Math.max(n,e+h)}if(j==null){h=a6.a2$
h.toString
h.lo(q.b7Q(a8))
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
break}i=u.Zv(k)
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
if(a1){g=a6.atQ(a0,j)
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
a3=d?n:a9.OA(a8,t,m,o,n)
a4=a6.Cz(a8,Math.min(x,o),n)
a5=a6.Fk(a8,o,n)
a6.dy=D.tJ(a5,a3>a4||x>0||a8.f!==0,a7,a7,a3,0,a4,0,a3,a7)
if(a3===n)a9.R8=!0
a9.CO()}}
A.bd_.prototype={
aZy(d){return new A.cmg(this.to,this.x1,null)}}
A.cmg.prototype={
aK(d){var x=new A.cj4(this.f,y.v.a(d),B.ar(y.e,y.g),0,null,null,B.aW())
x.aI()
return x},
aZ(d,e){e.sb8B(this.f)},
asP(d,e,f,g,h){var x,w
this.bd1(d,e,f,g,h)
x=this.f.Qf(d)
w=this.d.goF()
w.toString
w=x.aqR(w)
return w}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a_,[A.cmh,A.cmi,A.blY])
w(A.blZ,A.cmi)
w(A.aRw,D.pI)
w(A.cj4,D.Ek)
w(A.bd_,D.b3o)
w(A.cmg,D.zp)})()
B.cm(b.typeUniverse,JSON.parse('{"aRw":{"pI":[],"Tv":[],"eV":["D"],"IH":[],"eu":[]},"cj4":{"Ek":[],"hw":[],"as":["D","pI"],"M":[],"b1":[],"as.1":"pI","as.0":"D"},"bd_":{"j":[],"b":[]},"cmg":{"zp":[],"aZ":[],"b":[]}}'))
var y={x:B.K("p<n>"),g:B.K("D"),z:B.K("oj"),t:B.K("aRw"),v:B.K("Tx"),c:B.K("pI"),e:B.K("x")};(function constants(){E.an3=new B.jc(0.4,0,1,1)
E.aoI=new B.L(20,0,20,3)
E.aHc=new B.cz([C.h2,C.M9,C.hF,C.M8],B.K("cz<fs,c2>"))
E.IL=new B.T(5,"scrolledUnder")})()};
(a=>{a["aSej0iqy2SfIuKfLM7HHXOC47Lk="]=a.current})($__dart_deferred_initializers__);