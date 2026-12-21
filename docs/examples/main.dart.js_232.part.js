((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
ooJ(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb4(e))return C.d.gb4(d)
x=C.d.GY(e,new A.mBm(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.A(w,u,(f-t)/(e[v]-t))
t.toString
return t},
nIC(d,e,f,g,h){var x,w,v=D.d3Z(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aM(v,v.$ti.c)
x.$flags=1
w=x
x=B.aN(w).l("b5<1,f>")
x=B.aM(new B.b5(w,new A.mvK(d,e,f,g,h),x),x.l("cw.E"))
x.$flags=1
return new A.iq6(x,w)},
o2r(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=A.nIC(d.a,d.Fl(),e.a,e.Fl(),f)
w=B.Gm(d.d,e.d,f)
w.toString
v=B.Gm(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dE(w,v,t,x.a,x.b,u)},
iq6:function iq6(d,e){this.a=d
this.b=e},
mBm:function mBm(d){this.a=d},
mvK:function mvK(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
M_:function M_(){},
dE:function dE(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
fPr:function fPr(d){this.a=d}},E,F
J=c[1]
B=c[0]
C=c[2]
D=c[354]
A=a.updateHolder(c[323],A)
E=c[380]
F=c[369]
A.iq6.prototype={}
A.M_.prototype={
Fl(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a6I(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a2u(d){return new A.dE(F.bW,E.bS,C.aA,B.eK(this.a.length,d,!1,y.o),this.b,this.c)},
jL(d,e){if(d==null)return this.Z(e)
return null},
jV(d,e){if(d==null)return this.Z(1-e)
return null},
auT(d,e){var x=this.c
if(x==null)x=null
else x=x.aiZ(d,e).a
return x}}
A.dE.prototype={
DY(d,e){var x=this
return B.jK(x.d.a2(e).B_(d),x.e.a2(e).B_(d),x.a,x.Fl(),x.f,x.auT(d,e))},
dY(d){return this.DY(d,null)},
Z(d){var x=this,w=x.a,v=B.aN(w).l("b5<1,f>")
w=B.aM(new B.b5(w,new A.fPr(d),v),v.l("cw.E"))
return new A.dE(x.d,x.e,x.f,w,x.b,x.c)},
a2u(d){var x=this
return new A.dE(x.d,x.e,x.f,B.eK(x.a.length,d,!1,y.o),x.b,x.c)},
jL(d,e){if(y.m.b(d))return A.o2r(d,this,e)
return this.akO(d,e)},
jV(d,e){if(y.m.b(d))return A.o2r(this,d,e)
return this.akP(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d8(e)!==B.b2(x))return!1
return e instanceof A.dE&&e.d.j(0,x.d)&&e.e.j(0,x.e)&&e.f===x.f&&J.H(e.c,x.c)&&B.bA(e.a,x.a)&&B.bA(e.b,x.b)},
ga7(d){var x=this,w=B.d5(x.a),v=x.b
v=v==null?null:B.d5(v)
return B.aJ(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aD(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aD(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aD(w,", ")+")"}}
var z=a.updateTypes([])
A.mBm.prototype={
$1(d){return d<=this.a},
$S:60}
A.mvK.prototype={
$1(d){var x=this,w=B.A(A.ooJ(x.a,x.b,d),A.ooJ(x.c,x.d,d),x.e)
w.toString
return w},
$S:181}
A.fPr.prototype={
$1(d){var x=B.A(null,d,this.a)
x.toString
return x},
$S:37};(function aliases(){var x=A.M_.prototype
x.akO=x.jL
x.akP=x.jV})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.iq6,A.M_])
x(B.dc,[A.mBm,A.mvK,A.fPr])
w(A.dE,A.M_)})()
B.cF(b.typeUniverse,JSON.parse('{"dE":{"M_":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("t"),m:B.L("dE?")}};
(a=>{a["5l/qYFFcJtyFGwNu0WtBGBTfTpM="]=a.current})($__dart_deferred_initializers__);