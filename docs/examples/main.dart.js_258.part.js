((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
l0N(d,e,f){var x,w,v,u,t
if(f<=C.e.gal(e))return C.e.gal(d)
if(f>=C.e.gb9(e))return C.e.gb9(d)
x=C.e.Dg(e,new A.jHU(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
kxF(d,e,f,g,h){var x,w,v=D.cmu(null,null,y.b)
v.F(0,e)
v.F(0,g)
x=B.aO(v,v.$ti.c)
x.$flags=1
w=x
x=B.aH(w).k("b6<1,e>")
x=B.aO(new B.b6(w,new A.jEo(d,e,f,g,h),x),x.k("ci.E"))
x.$flags=1
return new A.fHD(x,w)},
kNe(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.ac(f)
if(e==null)return d.ac(1-f)
x=A.kxF(d.a,d.C0(),e.a,e.C0(),f)
w=B.Bh(d.d,e.d,f)
w.toString
v=B.Bh(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dp(w,v,t,x.a,x.b,u)},
fHD:function fHD(d,e){this.a=d
this.b=e},
jHU:function jHU(d){this.a=d},
jEo:function jEo(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
IC:function IC(){},
dp:function dp(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
ewg:function ewg(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[320]
A=a.updateHolder(c[279],A)
E=c[362]
F=c[363]
A.fHD.prototype={}
A.IC.prototype={
C0(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.XH(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
Xj(d){return new A.dp(E.bU,F.bR,C.aC,B.ek(this.a.length,d,!1,y.o),this.b,this.c)},
iP(d,e){if(d==null)return this.ac(e)
return null},
iU(d,e){if(d==null)return this.ac(1-e)
return null},
alG(d,e){var x=this.c
if(x==null)x=null
else x=x.ab6(d,e).a
return x}}
A.dp.prototype={
Az(d,e){var x=this
return B.nR(x.d.Y(e).GR(d),x.e.Y(e).GR(d),x.a,x.C0(),x.f,x.alG(d,e))},
eM(d){return this.Az(d,null)},
ac(d){var x=this,w=x.a,v=B.aH(w).k("b6<1,e>")
w=B.aO(new B.b6(w,new A.ewg(d),v),v.k("ci.E"))
return new A.dp(x.d,x.e,x.f,w,x.b,x.c)},
Xj(d){var x=this
return new A.dp(x.d,x.e,x.f,B.ek(x.a.length,d,!1,y.o),x.b,x.c)},
iP(d,e){if(y.m.b(d))return A.kNe(d,this,e)
return this.acW(d,e)},
iU(d,e){if(y.m.b(d))return A.kNe(this,d,e)
return this.acX(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cI(e)!==B.aS(x))return!1
return e instanceof A.dp&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.z(e.c,x.c)&&B.bL(e.a,x.a)&&B.bL(e.b,x.b)},
ga3(d){var x=this,w=B.cG(x.a),v=x.b
v=v==null?null:B.cG(v)
return B.aF(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.ax(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.ax(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aW(w,", ")+")"}}
var z=a.updateTypes([])
A.jHU.prototype={
$1(d){return d<=this.a},
$S:56}
A.jEo.prototype={
$1(d){var x=this,w=B.w(A.l0N(x.a,x.b,d),A.l0N(x.c,x.d,d),x.e)
w.toString
return w},
$S:179}
A.ewg.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:32};(function aliases(){var x=A.IC.prototype
x.acW=x.iP
x.acX=x.iU})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a_,[A.fHD,A.IC])
x(B.cW,[A.jHU,A.jEo,A.ewg])
w(A.dp,A.IC)})()
B.cm(b.typeUniverse,JSON.parse('{"dp":{"IC":[]}}'))
var y={o:B.K("e"),h:B.K("p<n>"),b:B.K("q"),m:B.K("dp?")}};
(a=>{a["zj4YLimTSnDaZ8JgDTUJfVKMYWs="]=a.current})($__dart_deferred_initializers__);