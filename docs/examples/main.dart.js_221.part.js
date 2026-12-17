((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nXx(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb5(e))return C.d.gb5(d)
x=C.d.G5(e,new A.mcZ(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.z(w,u,(f-t)/(e[v]-t))
t.toString
return t},
njk(d,e,f,g,h){var x,w,v=F.d0W(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).l("b2<1,f>")
x=B.aL(new B.b2(w,new A.m7s(d,e,f,g,h),x),x.l("cs.E"))
x.$flags=1
return new A.ij7(x,w)},
nCP(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=A.njk(d.a,d.EC(),e.a,e.EC(),f)
w=B.FM(d.d,e.d,f)
w.toString
v=B.FM(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dG(w,v,t,x.a,x.b,u)},
ij7:function ij7(d,e){this.a=d
this.b=e},
mcZ:function mcZ(d){this.a=d},
m7s:function m7s(d,e,f,g,h){var _=this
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
fJB:function fJB(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[337],A)
D=c[397]
E=c[398]
F=c[359]
A.ij7.prototype={}
A.L_.prototype={
EC(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a4P(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a1g(d){return new A.dG(D.bU,E.bP,C.az,B.eG(this.a.length,d,!1,y.o),this.b,this.c)},
jE(d,e){if(d==null)return this.Z(e)
return null},
jL(d,e){if(d==null)return this.Z(1-e)
return null},
at2(d,e){var x=this.c
if(x==null)x=null
else x=x.aho(d,e).a
return x}}
A.dG.prototype={
Dd(d,e){var x=this
return B.jz(x.d.a_(e).Ag(d),x.e.a_(e).Ag(d),x.a,x.EC(),x.f,x.at2(d,e))},
dT(d){return this.Dd(d,null)},
Z(d){var x=this,w=x.a,v=B.aN(w).l("b2<1,f>")
w=B.aL(new B.b2(w,new A.fJB(d),v),v.l("cs.E"))
return new A.dG(x.d,x.e,x.f,w,x.b,x.c)},
a1g(d){var x=this
return new A.dG(x.d,x.e,x.f,B.eG(x.a.length,d,!1,y.o),x.b,x.c)},
jE(d,e){if(y.m.b(d))return A.nCP(d,this,e)
return this.ajb(d,e)},
jL(d,e){if(y.m.b(d))return A.nCP(this,d,e)
return this.ajc(d,e)},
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
A.mcZ.prototype={
$1(d){return d<=this.a},
$S:56}
A.m7s.prototype={
$1(d){var x=this,w=B.z(A.nXx(x.a,x.b,d),A.nXx(x.c,x.d,d),x.e)
w.toString
return w},
$S:174}
A.fJB.prototype={
$1(d){var x=B.z(null,d,this.a)
x.toString
return x},
$S:35};(function aliases(){var x=A.L_.prototype
x.ajb=x.jE
x.ajc=x.jL})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.ij7,A.L_])
x(B.d7,[A.mcZ,A.m7s,A.fJB])
w(A.dG,A.L_)})()
B.cz(b.typeUniverse,JSON.parse('{"dG":{"L_":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("r"),m:B.L("dG?")}};
(a=>{a["R/dkg+0XhILJuWSegVWiA1Gkrwo="]=a.current})($__dart_deferred_initializers__);