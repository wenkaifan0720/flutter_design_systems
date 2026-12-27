((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
vcR(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.Kz(e,new A.rBS(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.G(w,u,(f-t)/(e[v]-t))
t.toString
return t},
uc9(d,e,f,g,h){var x,w,v=D.cQv(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aD(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).n("bg<1,h>")
x=B.aD(new B.bg(w,new A.rve(d,e,f,g,h),x),x.n("c1.E"))
x.$flags=1
return new A.lmd(x,w)},
uG6(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.N(f)
if(e==null)return d.N(1-f)
x=A.uc9(d.a,d.LU(),e.a,e.LU(),f)
w=B.P9(d.d,e.d,f)
w.toString
v=B.P9(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dq(w,v,t,x.a,x.b,u)},
lmd:function lmd(d,e){this.a=d
this.b=e},
rBS:function rBS(d){this.a=d},
rve:function rve(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
W8:function W8(){},
dq:function dq(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
j6S:function j6S(d){this.a=d}},F
J=c[1]
B=c[0]
C=c[2]
D=c[457]
E=c[475]
A=a.updateHolder(c[428],A)
F=c[482]
A.lmd.prototype={}
A.W8.prototype={
LU(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Wd(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
afM(d){return new A.dq(F.bN,E.bL,C.ax,B.f1(this.a.length,d,!1,y.o),this.b,this.c)},
lp(d,e){if(d==null)return this.N(e)
return null},
lx(d,e){if(d==null)return this.N(1-e)
return null},
aQL(d,e){var x=this.c
if(x==null)x=null
else x=x.aBu(d,e).a
return x}}
A.dq.prototype={
FT(d,e){var x=this
return B.k1(x.d.a5(e).DB(d),x.e.a5(e).DB(d),x.a,x.LU(),x.f,x.aQL(d,e))},
dO(d){return this.FT(d,null)},
N(d){var x=this,w=x.a,v=B.aN(w).n("bg<1,h>")
w=B.aD(new B.bg(w,new A.j6S(d),v),v.n("c1.E"))
return new A.dq(x.d,x.e,x.f,w,x.b,x.c)},
afM(d){var x=this
return new A.dq(x.d,x.e,x.f,B.f1(x.a.length,d,!1,y.o),x.b,x.c)},
lp(d,e){if(y.m.b(d))return A.uG6(d,this,e)
return this.aDw(d,e)},
lx(d,e){if(y.m.b(d))return A.uG6(this,d,e)
return this.aDx(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dU(e)!==B.bq(x))return!1
return e instanceof A.dq&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.K(e.c,x.c)&&B.by(e.a,x.a)&&B.by(e.b,x.b)},
gaa(d){var x=this,w=B.dx(x.a),v=x.b
v=v==null?null:B.dx(v)
return B.aY(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
W(d){var x=this,w=B.a(["begin: "+x.d.W(0),"end: "+x.e.W(0),"colors: "+B.aR(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aR(v))
w.push("tileMode: "+x.f.W(0))
v=x.c
if(v!=null)w.push("transform: "+v.W(0))
return"LinearGradient("+C.d.ao(w,", ")+")"}}
var z=a.updateTypes([])
A.rBS.prototype={
$1(d){return d<=this.a},
$S:75}
A.rve.prototype={
$1(d){var x=this,w=B.G(A.vcR(x.a,x.b,d),A.vcR(x.c,x.d,d),x.e)
w.toString
return w},
$S:122}
A.j6S.prototype={
$1(d){var x=B.G(null,d,this.a)
x.toString
return x},
$S:47};(function aliases(){var x=A.W8.prototype
x.aDw=x.lp
x.aDx=x.lx})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.af,[A.lmd,A.W8])
x(B.dn,[A.rBS,A.rve,A.j6S])
w(A.dq,A.W8)})()
B.cB(b.typeUniverse,JSON.parse('{"dq":{"W8":[]}}'))
var y={o:B.Q("h"),h:B.Q("o<j>"),b:B.Q("n"),m:B.Q("dq?")}};
(a=>{a["SkZNKVUFJhuVbTAD7YRSXPPHlNk="]=a.current})($__dart_deferred_initializers__);