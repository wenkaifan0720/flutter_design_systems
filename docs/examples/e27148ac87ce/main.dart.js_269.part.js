((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,E,A={
vis(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.KF(e,new A.rGN(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.G(w,u,(f-t)/(e[v]-t))
t.toString
return t},
uhE(d,e,f,g,h){var x,w,v=D.cRn(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aD(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).n("bi<1,h>")
x=B.aD(new B.bi(w,new A.rA9(d,e,f,g,h),x),x.n("c1.E"))
x.$flags=1
return new A.lp9(x,w)},
uLG(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.N(f)
if(e==null)return d.N(1-f)
x=A.uhE(d.a,d.M1(),e.a,e.M1(),f)
w=B.Pg(d.d,e.d,f)
w.toString
v=B.Pg(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dn(w,v,t,x.a,x.b,u)},
lp9:function lp9(d,e){this.a=d
this.b=e},
rGN:function rGN(d){this.a=d},
rA9:function rA9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Wg:function Wg(){},
dn:function dn(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
j9B:function j9B(d){this.a=d}},F
J=c[1]
B=c[0]
C=c[2]
D=c[455]
E=c[474]
A=a.updateHolder(c[427],A)
F=c[481]
A.lp9.prototype={}
A.Wg.prototype={
M1(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Wl(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
afV(d){return new A.dn(F.bN,E.bK,C.ax,B.f2(this.a.length,d,!1,y.o),this.b,this.c)},
lr(d,e){if(d==null)return this.N(e)
return null},
lz(d,e){if(d==null)return this.N(1-e)
return null},
aQY(d,e){var x=this.c
if(x==null)x=null
else x=x.aBF(d,e).a
return x}}
A.dn.prototype={
FV(d,e){var x=this
return B.k5(x.d.a5(e).DE(d),x.e.a5(e).DE(d),x.a,x.M1(),x.f,x.aQY(d,e))},
dM(d){return this.FV(d,null)},
N(d){var x=this,w=x.a,v=B.aN(w).n("bi<1,h>")
w=B.aD(new B.bi(w,new A.j9B(d),v),v.n("c1.E"))
return new A.dn(x.d,x.e,x.f,w,x.b,x.c)},
afV(d){var x=this
return new A.dn(x.d,x.e,x.f,B.f2(x.a.length,d,!1,y.o),x.b,x.c)},
lr(d,e){if(y.m.b(d))return A.uLG(d,this,e)
return this.aDF(d,e)},
lz(d,e){if(y.m.b(d))return A.uLG(this,d,e)
return this.aDG(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dY(e)!==B.br(x))return!1
return e instanceof A.dn&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.L(e.c,x.c)&&B.by(e.a,x.a)&&B.by(e.b,x.b)},
gaa(d){var x=this,w=B.dx(x.a),v=x.b
v=v==null?null:B.dx(v)
return B.aZ(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
W(d){var x=this,w=B.a(["begin: "+x.d.W(0),"end: "+x.e.W(0),"colors: "+B.aR(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aR(v))
w.push("tileMode: "+x.f.W(0))
v=x.c
if(v!=null)w.push("transform: "+v.W(0))
return"LinearGradient("+C.d.ap(w,", ")+")"}}
var z=a.updateTypes([])
A.rGN.prototype={
$1(d){return d<=this.a},
$S:74}
A.rA9.prototype={
$1(d){var x=this,w=B.G(A.vis(x.a,x.b,d),A.vis(x.c,x.d,d),x.e)
w.toString
return w},
$S:120}
A.j9B.prototype={
$1(d){var x=B.G(null,d,this.a)
x.toString
return x},
$S:48};(function aliases(){var x=A.Wg.prototype
x.aDF=x.lr
x.aDG=x.lz})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.ag,[A.lp9,A.Wg])
x(B.dp,[A.rGN,A.rA9,A.j9B])
w(A.dn,A.Wg)})()
B.cB(b.typeUniverse,JSON.parse('{"dn":{"Wg":[]}}'))
var y={o:B.Q("h"),h:B.Q("o<j>"),b:B.Q("n"),m:B.Q("dn?")}};
(a=>{a["B4qvPE8J3K+f9Z5CihzF+3Vz8TQ="]=a.current})($__dart_deferred_initializers__);