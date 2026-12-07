((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
kUI(d,e,f){var x,w,v,u,t
if(f<=C.e.gaj(e))return C.e.gaj(d)
if(f>=C.e.gb9(e))return C.e.gb9(d)
x=C.e.Da(e,new A.jBy(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
kqY(d,e,f,g,h){var x,w,v=E.ckR(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aP(v,v.$ti.c)
x.$flags=1
w=x
x=B.aJ(w).k("b8<1,e>")
x=B.aP(new B.b8(w,new A.jy5(d,e,f,g,h),x),x.k("cj.E"))
x.$flags=1
return new A.fD8(x,w)},
kGf(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a9(f)
if(e==null)return d.a9(1-f)
x=A.kqY(d.a,d.BX(),e.a,e.BX(),f)
w=B.Bb(d.d,e.d,f)
w.toString
v=B.Bb(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dn(w,v,t,x.a,x.b,u)},
fD8:function fD8(d,e){this.a=d
this.b=e},
jBy:function jBy(d){this.a=d},
jy5:function jy5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
In:function In(){},
dn:function dn(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
eso:function eso(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[273],A)
D=c[354]
E=c[313]
F=c[327]
A.fD8.prototype={}
A.In.prototype={
BX(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.X0(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
X9(d){return new A.dn(F.bT,D.bQ,C.aA,B.ej(this.a.length,d,!1,y.o),this.b,this.c)},
iT(d,e){if(d==null)return this.a9(e)
return null},
iZ(d,e){if(d==null)return this.a9(1-e)
return null},
alh(d,e){var x=this.c
if(x==null)x=null
else x=x.aaM(d,e).a
return x}}
A.dn.prototype={
Aw(d,e){var x=this
return B.nU(x.d.Y(e).GR(d),x.e.Y(e).GR(d),x.a,x.BX(),x.f,x.alh(d,e))},
eL(d){return this.Aw(d,null)},
a9(d){var x=this,w=x.a,v=B.aJ(w).k("b8<1,e>")
w=B.aP(new B.b8(w,new A.eso(d),v),v.k("cj.E"))
return new A.dn(x.d,x.e,x.f,w,x.b,x.c)},
X9(d){var x=this
return new A.dn(x.d,x.e,x.f,B.ej(x.a.length,d,!1,y.o),x.b,x.c)},
iT(d,e){if(y.m.b(d))return A.kGf(d,this,e)
return this.acE(d,e)},
iZ(d,e){if(y.m.b(d))return A.kGf(this,d,e)
return this.acF(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cE(e)!==B.aT(x))return!1
return e instanceof A.dn&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.y(e.c,x.c)&&B.bK(e.a,x.a)&&B.bK(e.b,x.b)},
ga2(d){var x=this,w=B.cC(x.a),v=x.b
v=v==null?null:B.cC(v)
return B.aE(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.ax(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.ax(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aT(w,", ")+")"}}
var z=a.updateTypes([])
A.jBy.prototype={
$1(d){return d<=this.a},
$S:55}
A.jy5.prototype={
$1(d){var x=this,w=B.w(A.kUI(x.a,x.b,d),A.kUI(x.c,x.d,d),x.e)
w.toString
return w},
$S:177}
A.eso.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.In.prototype
x.acE=x.iT
x.acF=x.iZ})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.Z,[A.fD8,A.In])
x(B.cV,[A.jBy,A.jy5,A.eso])
w(A.dn,A.In)})()
B.cr(b.typeUniverse,JSON.parse('{"dn":{"In":[]}}'))
var y={o:B.I("e"),h:B.I("p<n>"),b:B.I("q"),m:B.I("dn?")}};
(a=>{a["fqYyHKoY8SmeT1x347lTOzA5AIo="]=a.current})($__dart_deferred_initializers__);