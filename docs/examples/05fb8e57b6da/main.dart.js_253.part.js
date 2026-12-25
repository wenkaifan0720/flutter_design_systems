((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
pKL(d,e,f){var x,w,v,u,t
if(f<=C.d.gah(e))return C.d.gah(d)
if(f>=C.d.gb1(e))return C.d.gb1(d)
x=C.d.Gv(e,new A.nM5(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.E(w,u,(f-t)/(e[v]-t))
t.toString
return t},
oWR(d,e,f,g,h){var x,w,v=D.dl_(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aP(w).m("b7<1,f>")
x=B.aL(new B.b7(w,new A.nGh(d,e,f,g,h),x),x.m("cb.E"))
x.$flags=1
return new A.j_l(x,w)},
pjw(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=A.oWR(d.a,d.Hy(),e.a,e.Hy(),f)
w=B.IE(d.d,e.d,f)
w.toString
v=B.IE(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dK(w,v,t,x.a,x.b,u)},
j_l:function j_l(d,e){this.a=d
this.b=e},
nM5:function nM5(d){this.a=d},
nGh:function nGh(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
OM:function OM(){},
dK:function dK(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
hh9:function hh9(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[396]
A=a.updateHolder(c[362],A)
E=c[421]
F=c[410]
A.j_l.prototype={}
A.OM.prototype={
Hy(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Y3(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a81(d){return new A.dK(F.bT,E.bS,C.ay,B.ew(this.a.length,d,!1,y.o),this.b,this.c)},
kj(d,e){if(d==null)return this.W(e)
return null},
kt(d,e){if(d==null)return this.W(1-e)
return null},
aEn(d,e){var x=this.c
if(x==null)x=null
else x=x.aqV(d,e).a
return x}}
A.dK.prototype={
G6(d,e){var x=this
return B.jt(x.d.a5(e).BA(d),x.e.a5(e).BA(d),x.a,x.Hy(),x.f,x.aEn(d,e))},
e2(d){return this.G6(d,null)},
W(d){var x=this,w=x.a,v=B.aP(w).m("b7<1,f>")
w=B.aL(new B.b7(w,new A.hh9(d),v),v.m("cb.E"))
return new A.dK(x.d,x.e,x.f,w,x.b,x.c)},
a81(d){var x=this
return new A.dK(x.d,x.e,x.f,B.ew(x.a.length,d,!1,y.o),x.b,x.c)},
kj(d,e){if(y.m.b(d))return A.pjw(d,this,e)
return this.asN(d,e)},
kt(d,e){if(y.m.b(d))return A.pjw(this,d,e)
return this.asO(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dn(e)!==B.b4(x))return!1
return e instanceof A.dK&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.I(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga8(d){var x=this,w=B.dc(x.a),v=x.b
v=v==null?null:B.dc(v)
return B.aM(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aK(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.ao(w,", ")+")"}}
var z=a.updateTypes([])
A.nM5.prototype={
$1(d){return d<=this.a},
$S:57}
A.nGh.prototype={
$1(d){var x=this,w=B.E(A.pKL(x.a,x.b,d),A.pKL(x.c,x.d,d),x.e)
w.toString
return w},
$S:147}
A.hh9.prototype={
$1(d){var x=B.E(null,d,this.a)
x.toString
return x},
$S:38};(function aliases(){var x=A.OM.prototype
x.asN=x.kj
x.asO=x.kt})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.j_l,A.OM])
x(B.d7,[A.nM5,A.nGh,A.hh9])
w(A.dK,A.OM)})()
B.cv(b.typeUniverse,JSON.parse('{"dK":{"OM":[]}}'))
var y={o:B.M("f"),h:B.M("o<m>"),b:B.M("p"),m:B.M("dK?")}};
(a=>{a["EGT73mV9PUkfLK44AzRVYWryiDc="]=a.current})($__dart_deferred_initializers__);