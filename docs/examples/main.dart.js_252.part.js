((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
kXq(d,e,f){var x,w,v,u,t
if(f<=C.e.gak(e))return C.e.gak(d)
if(f>=C.e.gb9(e))return C.e.gb9(d)
x=C.e.Dg(e,new A.jE2(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.w(w,u,(f-t)/(e[v]-t))
t.toString
return t},
ktw(d,e,f,g,h){var x,w,v=E.cm_(null,null,y.b)
v.E(0,e)
v.E(0,g)
x=B.aM(v,v.$ti.c)
x.$flags=1
w=x
x=B.aG(w).k("b5<1,e>")
x=B.aM(new B.b5(w,new A.jAC(d,e,f,g,h),x),x.k("cg.E"))
x.$flags=1
return new A.fF9(x,w)},
kIU(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a9(f)
if(e==null)return d.a9(1-f)
x=A.ktw(d.a,d.C0(),e.a,e.C0(),f)
w=B.Bn(d.d,e.d,f)
w.toString
v=B.Bn(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dm(w,v,t,x.a,x.b,u)},
fF9:function fF9(d,e){this.a=d
this.b=e},
jE2:function jE2(d){this.a=d},
jAC:function jAC(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
IE:function IE(){},
dm:function dm(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
eug:function eug(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[279],A)
D=c[362]
E=c[321]
F=c[335]
A.fF9.prototype={}
A.IE.prototype={
C0(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.Xk(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
Xx(d){return new A.dm(F.bT,D.bQ,C.az,B.ej(this.a.length,d,!1,y.o),this.b,this.c)},
iT(d,e){if(d==null)return this.a9(e)
return null},
j_(d,e){if(d==null)return this.a9(1-e)
return null},
alY(d,e){var x=this.c
if(x==null)x=null
else x=x.abp(d,e).a
return x}}
A.dm.prototype={
AD(d,e){var x=this
return B.o1(x.d.Y(e).H0(d),x.e.Y(e).H0(d),x.a,x.C0(),x.f,x.alY(d,e))},
eL(d){return this.AD(d,null)},
a9(d){var x=this,w=x.a,v=B.aG(w).k("b5<1,e>")
w=B.aM(new B.b5(w,new A.eug(d),v),v.k("cg.E"))
return new A.dm(x.d,x.e,x.f,w,x.b,x.c)},
Xx(d){var x=this
return new A.dm(x.d,x.e,x.f,B.ej(x.a.length,d,!1,y.o),x.b,x.c)},
iT(d,e){if(y.m.b(d))return A.kIU(d,this,e)
return this.adh(d,e)},
j_(d,e){if(y.m.b(d))return A.kIU(this,d,e)
return this.adi(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.cA(e)!==B.aS(x))return!1
return e instanceof A.dm&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.y(e.c,x.c)&&B.bK(e.a,x.a)&&B.bK(e.b,x.b)},
ga2(d){var x=this,w=B.cC(x.a),v=x.b
v=v==null?null:B.cC(v)
return B.aE(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
H(d){var x=this,w=B.a(["begin: "+x.d.H(0),"end: "+x.e.H(0),"colors: "+B.au(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.au(v))
w.push("tileMode: "+x.f.H(0))
v=x.c
if(v!=null)w.push("transform: "+v.H(0))
return"LinearGradient("+C.e.aT(w,", ")+")"}}
var z=a.updateTypes([])
A.jE2.prototype={
$1(d){return d<=this.a},
$S:54}
A.jAC.prototype={
$1(d){var x=this,w=B.w(A.kXq(x.a,x.b,d),A.kXq(x.c,x.d,d),x.e)
w.toString
return w},
$S:176}
A.eug.prototype={
$1(d){var x=B.w(null,d,this.a)
x.toString
return x},
$S:31};(function aliases(){var x=A.IE.prototype
x.adh=x.iT
x.adi=x.j_})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.X,[A.fF9,A.IE])
x(B.cU,[A.jE2,A.jAC,A.eug])
w(A.dm,A.IE)})()
B.cl(b.typeUniverse,JSON.parse('{"dm":{"IE":[]}}'))
var y={o:B.I("e"),h:B.I("p<n>"),b:B.I("q"),m:B.I("dm?")}};
(a=>{a["bM/gkLUnaI14QxDPwcU2R2se89I="]=a.current})($__dart_deferred_initializers__);