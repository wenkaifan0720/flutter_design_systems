((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
kzQ(d,e,f){var x,w,v,u,t
if(f<=C.d.gal(e))return C.d.gal(d)
if(f>=C.d.gbc(e))return C.d.gbc(d)
x=C.d.D_(e,new A.jjp(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
k6N(d,e,f,g,h){var x,w,v=E.cgk(null,null,y.b)
v.F(0,e)
v.F(0,g)
x=B.aO(v,v.$ti.c)
x.$flags=1
w=x
x=B.aI(w).k("b4<1,e>")
x=B.aO(new B.b4(w,new A.jg6(d,e,f,g,h),x),x.k("cg.E"))
x.$flags=1
return new A.fqW(x,w)},
klA(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.aa(f)
if(e==null)return d.aa(1-f)
x=A.k6N(d.a,d.BL(),e.a,e.BL(),f)
w=B.AG(d.d,e.d,f)
w.toString
v=B.AG(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dj(w,v,t,x.a,x.b,u)},
fqW:function fqW(d,e){this.a=d
this.b=e},
jjp:function jjp(d){this.a=d},
jg6:function jg6(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
HI:function HI(){},
dj:function dj(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
ej8:function ej8(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[279],A)
D=c[354]
E=c[313]
F=c[327]
A.fqW.prototype={}
A.HI.prototype={
BL(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.W9(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
Xe(d){return new A.dj(F.bQ,D.bO,C.au,B.ed(this.a.length,d,!1,y.o),this.b,this.c)},
iN(d,e){if(d==null)return this.aa(e)
return null},
iU(d,e){if(d==null)return this.aa(1-e)
return null},
alv(d,e){var x=this.c
if(x==null)x=null
else x=x.aaY(d,e).a
return x}}
A.dj.prototype={
Al(d,e){var x=this
return B.nJ(x.d.X(e).GP(d),x.e.X(e).GP(d),x.a,x.BL(),x.f,x.alv(d,e))},
eC(d){return this.Al(d,null)},
aa(d){var x=this,w=x.a,v=B.aI(w).k("b4<1,e>")
w=B.aO(new B.b4(w,new A.ej8(d),v),v.k("cg.E"))
return new A.dj(x.d,x.e,x.f,w,x.b,x.c)},
Xe(d){var x=this
return new A.dj(x.d,x.e,x.f,B.ed(x.a.length,d,!1,y.o),x.b,x.c)},
iN(d,e){if(y.m.b(d))return A.klA(d,this,e)
return this.acP(d,e)},
iU(d,e){if(y.m.b(d))return A.klA(this,d,e)
return this.acQ(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cy(e)!==B.aR(x))return!1
return e instanceof A.dj&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.y(e.c,x.c)&&B.bM(e.a,x.a)&&B.bM(e.b,x.b)},
ga1(d){var x=this,w=B.cE(x.a),v=x.b
v=v==null?null:B.cE(v)
return B.aD(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
G(d){var x=this,w=B.a(["begin: "+x.d.G(0),"end: "+x.e.G(0),"colors: "+B.at(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.at(v))
w.push("tileMode: "+x.f.G(0))
v=x.c
if(v!=null)w.push("transform: "+v.G(0))
return"LinearGradient("+C.d.aT(w,", ")+")"}}
var z=a.updateTypes([])
A.jjp.prototype={
$1(d){return d<=this.a},
$S:54}
A.jg6.prototype={
$1(d){var x=this,w=B.w(A.kzQ(x.a,x.b,d),A.kzQ(x.c,x.d,d),x.e)
w.toString
return w},
$S:172}
A.ej8.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.HI.prototype
x.acP=x.iN
x.acQ=x.iU})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.U,[A.fqW,A.HI])
x(B.cO,[A.jjp,A.jg6,A.ej8])
w(A.dj,A.HI)})()
B.ck(b.typeUniverse,JSON.parse('{"dj":{"HI":[]}}'))
var y={o:B.H("e"),h:B.H("o<n>"),b:B.H("q"),m:B.H("dj?")}};
(a=>{a["rks8Anp3Fv2lMc7wL7eolszuXyI="]=a.current})($__dart_deferred_initializers__);