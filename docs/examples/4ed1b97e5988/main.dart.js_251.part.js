((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pB_(d,e,f){var x,w,v,u,t
if(f<=C.d.gag(e))return C.d.gag(d)
if(f>=C.d.gb_(e))return C.d.gb_(d)
x=C.d.IM(e,new A.nD_(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.F(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oNv(d,e,f,g,h){var x,w,v=D.diI(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aO(w).m("be<1,f>")
x=B.aL(new B.be(w,new A.nxa(d,e,f,g,h),x),x.m("cb.E"))
x.$flags=1
return new A.iUb(x,w)},
pa6(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oNv(d.a,d.GY(),e.a,e.GY(),f)
w=B.Ih(d.d,e.d,f)
w.toString
v=B.Ih(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dH(w,v,t,x.a,x.b,u)},
iUb:function iUb(d,e){this.a=d
this.b=e},
nD_:function nD_(d){this.a=d},
nxa:function nxa(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Ox:function Ox(){},
dH:function dH(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hcL:function hcL(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[391]
A=a.updateHolder(c[357],A)
E=c[416]
F=c[405]
A.iUb.prototype={}
A.Ox.prototype={
GY(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Xy(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a6C(d){return new A.dH(F.bS,E.bR,C.az,B.eK(this.a.length,d,!1,y.o),this.b,this.c)},
kg(d,e){if(d==null)return this.W(e)
return null},
kq(d,e){if(d==null)return this.W(1-e)
return null},
aCc(d,e){var x=this.c
if(x==null)x=null
else x=x.ap9(d,e).a
return x}}
A.dH.prototype={
Fu(d,e){var x=this
return B.k3(x.d.a5(e).B3(d),x.e.a5(e).B3(d),x.a,x.GY(),x.f,x.aCc(d,e))},
dZ(d){return this.Fu(d,null)},
W(d){var x=this,w=x.a,v=B.aO(w).m("be<1,f>")
w=B.aL(new B.be(w,new A.hcL(d),v),v.m("cb.E"))
return new A.dH(x.d,x.e,x.f,w,x.b,x.c)},
a6C(d){var x=this
return new A.dH(x.d,x.e,x.f,B.eK(x.a.length,d,!1,y.o),x.b,x.c)},
kg(d,e){if(y.m.b(d))return A.pa6(d,this,e)
return this.ar0(d,e)},
kq(d,e){if(y.m.b(d))return A.pa6(this,d,e)
return this.ar1(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==B.b7(x))return!1
return e instanceof A.dH&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bx(e.a,x.a)&&B.bx(e.b,x.b)},
ga8(d){var x=this,w=B.dc(x.a),v=x.b
v=v==null?null:B.dc(v)
return B.aM(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aJ(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aJ(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
A.nD_.prototype={
$1(d){return d<=this.a},
$S:66}
A.nxa.prototype={
$1(d){var x=this,w=B.F(A.pB_(x.a,x.b,d),A.pB_(x.c,x.d,d),x.e)
w.toString
return w},
$S:146}
A.hcL.prototype={
$1(d){var x=B.F(null,d,this.a)
x.toString
return x},
$S:38};(function aliases(){var x=A.Ox.prototype
x.ar0=x.kg
x.ar1=x.kq})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iUb,A.Ox])
x(B.d6,[A.nD_,A.nxa,A.hcL])
w(A.dH,A.Ox)})()
B.cv(b.typeUniverse,JSON.parse('{"dH":{"Ox":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("p"),m:B.M("dH?")}};
(a=>{a["+1Br7XD5exG0IOH7ZTvEEBLddOc="]=a.current})($__dart_deferred_initializers__);