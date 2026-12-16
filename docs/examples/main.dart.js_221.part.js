((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nW6(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.Ga(e,new A.mbN(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.z(w,u,(f-t)/(e[v]-t))
t.toString
return t},
ni0(d,e,f,g,h){var x,w,v=F.d00(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aM(w).l("b2<1,f>")
x=B.aL(new B.b2(w,new A.m6l(d,e,f,g,h),x),x.l("cp.E"))
x.$flags=1
return new A.iia(x,w)},
nBr(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=A.ni0(d.a,d.EH(),e.a,e.EH(),f)
w=B.FE(d.d,e.d,f)
w.toString
v=B.FE(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dz(w,v,t,x.a,x.b,u)},
iia:function iia(d,e){this.a=d
this.b=e},
mbN:function mbN(d){this.a=d},
m6l:function m6l(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
KV:function KV(){},
dz:function dz(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
fIP:function fIP(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[337],A)
D=c[397]
E=c[398]
F=c[359]
A.iia.prototype={}
A.KV.prototype={
EH(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a4F(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a1a(d){return new A.dz(D.bQ,E.bO,C.ay,B.eE(this.a.length,d,!1,y.o),this.b,this.c)},
jF(d,e){if(d==null)return this.Z(e)
return null},
jM(d,e){if(d==null)return this.Z(1-e)
return null},
asY(d,e){var x=this.c
if(x==null)x=null
else x=x.ahj(d,e).a
return x}}
A.dz.prototype={
Dl(d,e){var x=this
return B.jy(x.d.a_(e).Al(d),x.e.a_(e).Al(d),x.a,x.EH(),x.f,x.asY(d,e))},
dK(d){return this.Dl(d,null)},
Z(d){var x=this,w=x.a,v=B.aM(w).l("b2<1,f>")
w=B.aL(new B.b2(w,new A.fIP(d),v),v.l("cp.E"))
return new A.dz(x.d,x.e,x.f,w,x.b,x.c)},
a1a(d){var x=this
return new A.dz(x.d,x.e,x.f,B.eE(x.a.length,d,!1,y.o),x.b,x.c)},
jF(d,e){if(y.m.b(d))return A.nBr(d,this,e)
return this.aj7(d,e)},
jM(d,e){if(y.m.b(d))return A.nBr(this,d,e)
return this.aj8(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d8(e)!==B.b_(x))return!1
return e instanceof A.dz&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.G(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga7(d){var x=this,w=B.d1(x.a),v=x.b
v=v==null?null:B.d1(v)
return B.aJ(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aC(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aC(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aC(w,", ")+")"}}
var z=a.updateTypes([])
A.mbN.prototype={
$1(d){return d<=this.a},
$S:57}
A.m6l.prototype={
$1(d){var x=this,w=B.z(A.nW6(x.a,x.b,d),A.nW6(x.c,x.d,d),x.e)
w.toString
return w},
$S:173}
A.fIP.prototype={
$1(d){var x=B.z(null,d,this.a)
x.toString
return x},
$S:37};(function aliases(){var x=A.KV.prototype
x.aj7=x.jF
x.aj8=x.jM})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iia,A.KV])
x(B.d6,[A.mbN,A.m6l,A.fIP])
w(A.dz,A.KV)})()
B.cy(b.typeUniverse,JSON.parse('{"dz":{"KV":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("r"),m:B.L("dz?")}};
(a=>{a["ODtW9ze5oMvAjvJtHL1iKWAtU6o="]=a.current})($__dart_deferred_initializers__);