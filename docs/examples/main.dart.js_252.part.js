((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
kVY(d,e,f){var x,w,v,u,t
if(f<=C.e.gal(e))return C.e.gal(d)
if(f>=C.e.gb9(e))return C.e.gb9(d)
x=C.e.Df(e,new A.jCE(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
ks5(d,e,f,g,h){var x,w,v=E.clR(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aM(v,v.$ti.c)
x.$flags=1
w=x
x=B.aF(w).k("b5<1,e>")
x=B.aM(new B.b5(w,new A.jzd(d,e,f,g,h),x),x.k("cf.E"))
x.$flags=1
return new A.fE2(x,w)},
kHr(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.aa(f)
if(e==null)return d.aa(1-f)
x=A.ks5(d.a,d.C_(),e.a,e.C_(),f)
w=B.Be(d.d,e.d,f)
w.toString
v=B.Be(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dm(w,v,t,x.a,x.b,u)},
fE2:function fE2(d,e){this.a=d
this.b=e},
jCE:function jCE(d){this.a=d},
jzd:function jzd(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Iw:function Iw(){},
dm:function dm(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
etZ:function etZ(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[278],A)
D=c[361]
E=c[320]
F=c[334]
A.fE2.prototype={}
A.Iw.prototype={
C_(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Xf(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
Xw(d){return new A.dm(F.bR,D.bM,C.az,B.ej(this.a.length,d,!1,y.o),this.b,this.c)},
iS(d,e){if(d==null)return this.aa(e)
return null},
j_(d,e){if(d==null)return this.aa(1-e)
return null},
alV(d,e){var x=this.c
if(x==null)x=null
else x=x.abk(d,e).a
return x}}
A.dm.prototype={
AC(d,e){var x=this
return B.o_(x.d.Y(e).H_(d),x.e.Y(e).H_(d),x.a,x.C_(),x.f,x.alV(d,e))},
eL(d){return this.AC(d,null)},
aa(d){var x=this,w=x.a,v=B.aF(w).k("b5<1,e>")
w=B.aM(new B.b5(w,new A.etZ(d),v),v.k("cf.E"))
return new A.dm(x.d,x.e,x.f,w,x.b,x.c)},
Xw(d){var x=this
return new A.dm(x.d,x.e,x.f,B.ej(x.a.length,d,!1,y.o),x.b,x.c)},
iS(d,e){if(y.m.b(d))return A.kHr(d,this,e)
return this.adb(d,e)},
j_(d,e){if(y.m.b(d))return A.kHr(this,d,e)
return this.adc(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cA(e)!==B.aS(x))return!1
return e instanceof A.dm&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.y(e.c,x.c)&&B.bJ(e.a,x.a)&&B.bJ(e.b,x.b)},
ga2(d){var x=this,w=B.cC(x.a),v=x.b
v=v==null?null:B.cC(v)
return B.aE(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.au(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.au(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aT(w,", ")+")"}}
var z=a.updateTypes([])
A.jCE.prototype={
$1(d){return d<=this.a},
$S:55}
A.jzd.prototype={
$1(d){var x=this,w=B.w(A.kVY(x.a,x.b,d),A.kVY(x.c,x.d,d),x.e)
w.toString
return w},
$S:172}
A.etZ.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.Iw.prototype
x.adb=x.iS
x.adc=x.j_})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.W,[A.fE2,A.Iw])
x(B.cT,[A.jCE,A.jzd,A.etZ])
w(A.dm,A.Iw)})()
B.cj(b.typeUniverse,JSON.parse('{"dm":{"Iw":[]}}'))
var y={o:B.I("e"),h:B.I("p<n>"),b:B.I("q"),m:B.I("dm?")}};
(a=>{a["Z7tc6cVIjWI6EVnnXysbaN1PDEk="]=a.current})($__dart_deferred_initializers__);