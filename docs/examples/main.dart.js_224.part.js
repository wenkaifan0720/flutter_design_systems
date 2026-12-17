((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nXw(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.Ge(e,new A.mcY(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.z(w,u,(f-t)/(e[v]-t))
t.toString
return t},
njj(d,e,f,g,h){var x,w,v=F.d0V(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).l("b2<1,f>")
x=B.aL(new B.b2(w,new A.m7r(d,e,f,g,h),x),x.l("cs.E"))
x.$flags=1
return new A.ij6(x,w)},
nCO(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=A.njj(d.a,d.EL(),e.a,e.EL(),f)
w=B.FM(d.d,e.d,f)
w.toString
v=B.FM(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dG(w,v,t,x.a,x.b,u)},
ij6:function ij6(d,e){this.a=d
this.b=e},
mcY:function mcY(d){this.a=d},
m7r:function m7r(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
L_:function L_(){},
dG:function dG(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
fJA:function fJA(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[337],A)
D=c[397]
E=c[398]
F=c[359]
A.ij6.prototype={}
A.L_.prototype={
EL(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a4P(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a1j(d){return new A.dG(D.bU,E.bP,C.az,B.eG(this.a.length,d,!1,y.o),this.b,this.c)},
jF(d,e){if(d==null)return this.Z(e)
return null},
jM(d,e){if(d==null)return this.Z(1-e)
return null},
at6(d,e){var x=this.c
if(x==null)x=null
else x=x.ahs(d,e).a
return x}}
A.dG.prototype={
Do(d,e){var x=this
return B.jy(x.d.a_(e).An(d),x.e.a_(e).An(d),x.a,x.EL(),x.f,x.at6(d,e))},
dS(d){return this.Do(d,null)},
Z(d){var x=this,w=x.a,v=B.aN(w).l("b2<1,f>")
w=B.aL(new B.b2(w,new A.fJA(d),v),v.l("cs.E"))
return new A.dG(x.d,x.e,x.f,w,x.b,x.c)},
a1j(d){var x=this
return new A.dG(x.d,x.e,x.f,B.eG(x.a.length,d,!1,y.o),x.b,x.c)},
jF(d,e){if(y.m.b(d))return A.nCO(d,this,e)
return this.ajf(d,e)},
jM(d,e){if(y.m.b(d))return A.nCO(this,d,e)
return this.ajg(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.da(e)!==B.b_(x))return!1
return e instanceof A.dG&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.G(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga7(d){var x=this,w=B.d2(x.a),v=x.b
v=v==null?null:B.d2(v)
return B.aH(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aC(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aC(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aC(w,", ")+")"}}
var z=a.updateTypes([])
A.mcY.prototype={
$1(d){return d<=this.a},
$S:56}
A.m7r.prototype={
$1(d){var x=this,w=B.z(A.nXw(x.a,x.b,d),A.nXw(x.c,x.d,d),x.e)
w.toString
return w},
$S:174}
A.fJA.prototype={
$1(d){var x=B.z(null,d,this.a)
x.toString
return x},
$S:35};(function aliases(){var x=A.L_.prototype
x.ajf=x.jF
x.ajg=x.jM})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.ij6,A.L_])
x(B.d7,[A.mcY,A.m7r,A.fJA])
w(A.dG,A.L_)})()
B.cz(b.typeUniverse,JSON.parse('{"dG":{"L_":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("r"),m:B.L("dG?")}};
(a=>{a["gDpJZKoHc+K1QHVODq1VxMpBo9s="]=a.current})($__dart_deferred_initializers__);