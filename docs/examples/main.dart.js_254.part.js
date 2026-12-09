((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
l4X(d,e,f){var x,w,v,u,t
if(f<=C.e.gal(e))return C.e.gal(d)
if(f>=C.e.gbb(e))return C.e.gbb(d)
x=C.e.Do(e,new A.jLe(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
kBf(d,e,f,g,h){var x,w,v=D.cmP(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aQ(v,v.$ti.c)
x.$flags=1
w=x
x=B.aI(w).k("b5<1,e>")
x=B.aQ(new B.b5(w,new A.jHI(d,e,f,g,h),x),x.k("cg.E"))
x.$flags=1
return new A.fJ5(x,w)},
kRi(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.ac(f)
if(e==null)return d.ac(1-f)
x=A.kBf(d.a,d.C5(),e.a,e.C5(),f)
w=B.Bu(d.d,e.d,f)
w.toString
v=B.Bu(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dl(w,v,t,x.a,x.b,u)},
fJ5:function fJ5(d,e){this.a=d
this.b=e},
jLe:function jLe(d){this.a=d},
jHI:function jHI(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
IC:function IC(){},
dl:function dl(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
ex_:function ex_(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[325]
A=a.updateHolder(c[284],A)
E=c[366]
F=c[367]
A.fJ5.prototype={}
A.IC.prototype={
C5(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.XT(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
XB(d){return new A.dl(E.bQ,F.bL,C.ax,B.el(this.a.length,d,!1,y.o),this.b,this.c)},
iO(d,e){if(d==null)return this.ac(e)
return null},
iS(d,e){if(d==null)return this.ac(1-e)
return null},
am8(d,e){var x=this.c
if(x==null)x=null
else x=x.abu(d,e).a
return x}}
A.dl.prototype={
AI(d,e){var x=this
return B.nH(x.d.Y(e).H2(d),x.e.Y(e).H2(d),x.a,x.C5(),x.f,x.am8(d,e))},
eN(d){return this.AI(d,null)},
ac(d){var x=this,w=x.a,v=B.aI(w).k("b5<1,e>")
w=B.aQ(new B.b5(w,new A.ex_(d),v),v.k("cg.E"))
return new A.dl(x.d,x.e,x.f,w,x.b,x.c)},
XB(d){var x=this
return new A.dl(x.d,x.e,x.f,B.el(x.a.length,d,!1,y.o),x.b,x.c)},
iO(d,e){if(y.m.b(d))return A.kRi(d,this,e)
return this.adn(d,e)},
iS(d,e){if(y.m.b(d))return A.kRi(this,d,e)
return this.ado(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cF(e)!==B.aS(x))return!1
return e instanceof A.dl&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.z(e.c,x.c)&&B.bM(e.a,x.a)&&B.bM(e.b,x.b)},
ga3(d){var x=this,w=B.cC(x.a),v=x.b
v=v==null?null:B.cC(v)
return B.aE(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x=this,w=B.a(["begin: "+x.d.I(0),"end: "+x.e.I(0),"colors: "+B.ay(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.ay(v))
w.push("tileMode: "+x.f.I(0))
v=x.c
if(v!=null)w.push("transform: "+v.I(0))
return"LinearGradient("+C.e.aW(w,", ")+")"}}
var z=a.updateTypes([])
A.jLe.prototype={
$1(d){return d<=this.a},
$S:57}
A.jHI.prototype={
$1(d){var x=this,w=B.w(A.l4X(x.a,x.b,d),A.l4X(x.c,x.d,d),x.e)
w.toString
return w},
$S:193}
A.ex_.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.IC.prototype
x.adn=x.iO
x.ado=x.iS})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.fJ5,A.IC])
x(B.cS,[A.jLe,A.jHI,A.ex_])
w(A.dl,A.IC)})()
B.ck(b.typeUniverse,JSON.parse('{"dl":{"IC":[]}}'))
var y={o:B.K("e"),h:B.K("p<n>"),b:B.K("q"),m:B.K("dl?")}};
(a=>{a["k8bthkAbW1TGHDQPuzLcFcBcTtc="]=a.current})($__dart_deferred_initializers__);