((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nYl(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb6(e))return C.d.gb6(d)
x=C.d.G6(e,new A.mdH(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.z(w,u,(f-t)/(e[v]-t))
t.toString
return t},
nk7(d,e,f,g,h){var x,w,v=F.d16(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).l("b2<1,f>")
x=B.aL(new B.b2(w,new A.m8a(d,e,f,g,h),x),x.l("cs.E"))
x.$flags=1
return new A.ijB(x,w)},
nDD(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a_(f)
if(e==null)return d.a_(1-f)
x=A.nk7(d.a,d.EC(),e.a,e.EC(),f)
w=B.FN(d.d,e.d,f)
w.toString
v=B.FN(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dH(w,v,t,x.a,x.b,u)},
ijB:function ijB(d,e){this.a=d
this.b=e},
mdH:function mdH(d){this.a=d},
m8a:function m8a(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
KZ:function KZ(){},
dH:function dH(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
fK0:function fK0(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[338],A)
D=c[398]
E=c[399]
F=c[360]
A.ijB.prototype={}
A.KZ.prototype={
EC(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a4W(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a1g(d){return new A.dH(D.bU,E.bP,C.az,B.eF(this.a.length,d,!1,y.o),this.b,this.c)},
jE(d,e){if(d==null)return this.a_(e)
return null},
jL(d,e){if(d==null)return this.a_(1-e)
return null},
ata(d,e){var x=this.c
if(x==null)x=null
else x=x.ahp(d,e).a
return x}}
A.dH.prototype={
Dd(d,e){var x=this
return B.jz(x.d.a1(e).Ag(d),x.e.a1(e).Ag(d),x.a,x.EC(),x.f,x.ata(d,e))},
dT(d){return this.Dd(d,null)},
a_(d){var x=this,w=x.a,v=B.aN(w).l("b2<1,f>")
w=B.aL(new B.b2(w,new A.fK0(d),v),v.l("cs.E"))
return new A.dH(x.d,x.e,x.f,w,x.b,x.c)},
a1g(d){var x=this
return new A.dH(x.d,x.e,x.f,B.eF(x.a.length,d,!1,y.o),x.b,x.c)},
jE(d,e){if(y.m.b(d))return A.nDD(d,this,e)
return this.ajc(d,e)},
jL(d,e){if(y.m.b(d))return A.nDD(this,d,e)
return this.ajd(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.da(e)!==B.b0(x))return!1
return e instanceof A.dH&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.G(e.c,x.c)&&B.bv(e.a,x.a)&&B.bv(e.b,x.b)},
ga7(d){var x=this,w=B.d2(x.a),v=x.b
v=v==null?null:B.d2(v)
return B.aH(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aC(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aC(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aD(w,", ")+")"}}
var z=a.updateTypes([])
A.mdH.prototype={
$1(d){return d<=this.a},
$S:55}
A.m8a.prototype={
$1(d){var x=this,w=B.z(A.nYl(x.a,x.b,d),A.nYl(x.c,x.d,d),x.e)
w.toString
return w},
$S:170}
A.fK0.prototype={
$1(d){var x=B.z(null,d,this.a)
x.toString
return x},
$S:36};(function aliases(){var x=A.KZ.prototype
x.ajc=x.jE
x.ajd=x.jL})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.ijB,A.KZ])
x(B.d8,[A.mdH,A.m8a,A.fK0])
w(A.dH,A.KZ)})()
B.cz(b.typeUniverse,JSON.parse('{"dH":{"KZ":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("r"),m:B.L("dH?")}};
(a=>{a["R4s1DFdPveuoTTe+mQuRB6E9eVU="]=a.current})($__dart_deferred_initializers__);