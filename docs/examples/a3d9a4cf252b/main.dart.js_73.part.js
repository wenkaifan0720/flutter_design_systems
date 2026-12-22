((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,A,D,C={
E4(d,e){var y,x,w,v,u,t,s,r,q,p=D.eU(d.C(1).ac()),o=p.c
o===$&&B.r()
y=D.eU(D.oq9(o))
o=p.a
o===$&&B.r()
x=p.b
x===$&&B.r()
w=p.c
v=o*3.141592653589793/180
u=y.a
u===$&&B.r()
t=u*3.141592653589793/180
u=Math.cos(v)
s=y.b
s===$&&B.r()
r=x*u-s*Math.cos(t)
q=p.b*Math.sin(v)-y.b*Math.sin(t)
return new C.dbP(o,x,w,e,Math.sqrt(r*r+q*q)<=1)},
dbP:function dbP(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ebc:function ebc(){}}
B=c[0]
A=c[2]
D=c[270]
C=a.updateHolder(c[191],C)
C.dbP.prototype={
m7(d){var y,x,w,v=this,u=A.h.E(d,0,100)
if(v.e)return B.bM(D.oq9(u))
y=v.b
x=Math.min(y,v.d)
if(!(u>=60))y=u<=40?x:x+(y-x)*(u-40)/20
w=D.eU(D.lY(v.a,y,u)).d
w===$&&B.r()
return B.bM(w)},
j(d,e){var y=this
if(e==null)return!1
return e instanceof C.dbP&&e.a===y.a&&e.b===y.b&&e.c===y.c&&e.d===y.d},
ga8(d){var y=this
return B.aM(y.a,y.b,y.c,y.d,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)}}
C.ebc.prototype={}
var z=a.updateTypes([]);(function inheritance(){var y=a.mixin,x=a.inherit
x(C.ebc,B.a8)
x(C.dbP,C.ebc)
y(C.ebc,B.bB)})()};
(a=>{a["iIL5sEvktytPqaFNk1wpuquzhGQ="]=a.current})($__dart_deferred_initializers__);