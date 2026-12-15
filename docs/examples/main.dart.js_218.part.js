((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
ntO(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb7(e))return C.d.gb7(d)
x=C.d.FJ(e,new A.lO3(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.z(w,u,(f-t)/(e[v]-t))
t.toString
return t},
mRJ(d,e,f,g,h){var x,w,v=F.cUX(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aL(v,v.$ti.c)
x.$flags=1
w=x
x=B.aM(w).l("b5<1,f>")
x=B.aL(new B.b5(w,new A.lIM(d,e,f,g,h),x),x.l("cx.E"))
x.$flags=1
return new A.i1N(x,w)},
n9U(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a1(f)
if(e==null)return d.a1(1-f)
x=A.mRJ(d.a,d.Eg(),e.a,e.Eg(),f)
w=B.F0(d.d,e.d,f)
w.toString
v=B.F0(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dB(w,v,t,x.a,x.b,u)},
i1N:function i1N(d,e){this.a=d
this.b=e},
lO3:function lO3(d){this.a=d},
lIM:function lIM(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
K6:function K6(){},
dB:function dB(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
fxH:function fxH(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[329],A)
D=c[388]
E=c[389]
F=c[350]
A.i1N.prototype={}
A.K6.prototype={
Eg(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a3q(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a0l(d){return new A.dB(D.c_,E.bX,C.ay,B.ey(this.a.length,d,!1,y.o),this.b,this.c)},
jv(d,e){if(d==null)return this.a1(e)
return null},
jE(d,e){if(d==null)return this.a1(1-e)
return null},
arH(d,e){var x=this.c
if(x==null)x=null
else x=x.agi(d,e).a
return x}}
A.dB.prototype={
CV(d,e){var x=this
return B.jq(x.d.Y(e).Jp(d),x.e.Y(e).Jp(d),x.a,x.Eg(),x.f,x.arH(d,e))},
dR(d){return this.CV(d,null)},
a1(d){var x=this,w=x.a,v=B.aM(w).l("b5<1,f>")
w=B.aL(new B.b5(w,new A.fxH(d),v),v.l("cx.E"))
return new A.dB(x.d,x.e,x.f,w,x.b,x.c)},
a0l(d){var x=this
return new A.dB(x.d,x.e,x.f,B.ey(x.a.length,d,!1,y.o),x.b,x.c)},
jv(d,e){if(y.m.b(d))return A.n9U(d,this,e)
return this.ai1(d,e)},
jE(d,e){if(y.m.b(d))return A.n9U(this,d,e)
return this.ai2(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d7(e)!==B.b_(x))return!1
return e instanceof A.dB&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.F(e.c,x.c)&&B.bx(e.a,x.a)&&B.bx(e.b,x.b)},
ga8(d){var x=this,w=B.d0(x.a),v=x.b
v=v==null?null:B.d0(v)
return B.aI(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aB(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aB(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aE(w,", ")+")"}}
var z=a.updateTypes([])
A.lO3.prototype={
$1(d){return d<=this.a},
$S:59}
A.lIM.prototype={
$1(d){var x=this,w=B.z(A.ntO(x.a,x.b,d),A.ntO(x.c,x.d,d),x.e)
w.toString
return w},
$S:186}
A.fxH.prototype={
$1(d){var x=B.z(null,d,this.a)
x.toString
return x},
$S:33};(function aliases(){var x=A.K6.prototype
x.ai1=x.jv
x.ai2=x.jE})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.i1N,A.K6])
x(B.da,[A.lO3,A.lIM,A.fxH])
w(A.dB,A.K6)})()
B.ct(b.typeUniverse,JSON.parse('{"dB":{"K6":[]}}'))
var y={o:B.L("f"),h:B.L("o<m>"),b:B.L("r"),m:B.L("dB?")}};
(a=>{a["/+qo3mDWdCCwgMeVoxQ0ka1x3Jg="]=a.current})($__dart_deferred_initializers__);