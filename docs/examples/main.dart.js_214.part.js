((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
n3O(d,e,f){var x,w,v,u,t
if(f<=C.d.gai(e))return C.d.gai(d)
if(f>=C.d.gb8(e))return C.d.gb8(d)
x=C.d.Fv(e,new A.lrN(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.y(w,u,(f-t)/(e[v]-t))
t.toString
return t},
msH(d,e,f,g,h){var x,w,v=F.cOz(null,null,y.b)
v.D(0,e)
v.D(0,g)
x=B.aM(v,v.$ti.c)
x.$flags=1
w=x
x=B.aO(w).l("b5<1,f>")
x=B.aM(new B.b5(w,new A.lmH(d,e,f,g,h),x),x.l("cE.E"))
x.$flags=1
return new A.hP9(x,w)},
mLH(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a7(f)
if(e==null)return d.a7(1-f)
x=A.msH(d.a,d.E3(),e.a,e.E3(),f)
w=B.Ep(d.d,e.d,f)
w.toString
v=B.Ep(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.dL(w,v,t,x.a,x.b,u)},
hP9:function hP9(d,e){this.a=d
this.b=e},
lrN:function lrN(d){this.a=d},
lmH:function lmH(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
Jw:function Jw(){},
dL:function dL(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
foj:function foj(d){this.a=d}},D,E,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[317],A)
D=c[379]
E=c[380]
F=c[341]
A.hP9.prototype={}
A.Jw.prototype={
E3(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.a2k(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
a_N(d){return new A.dL(D.c1,E.bZ,C.az,B.er(this.a.length,d,!1,y.o),this.b,this.c)},
jo(d,e){if(d==null)return this.a7(e)
return null},
jv(d,e){if(d==null)return this.a7(1-e)
return null},
aqH(d,e){var x=this.c
if(x==null)x=null
else x=x.afm(d,e).a
return x}}
A.dL.prototype={
CD(d,e){var x=this
return B.jn(x.d.Y(e).Ja(d),x.e.Y(e).Ja(d),x.a,x.E3(),x.f,x.aqH(d,e))},
dU(d){return this.CD(d,null)},
a7(d){var x=this,w=x.a,v=B.aO(w).l("b5<1,f>")
w=B.aM(new B.b5(w,new A.foj(d),v),v.l("cE.E"))
return new A.dL(x.d,x.e,x.f,w,x.b,x.c)},
a_N(d){var x=this
return new A.dL(x.d,x.e,x.f,B.er(x.a.length,d,!1,y.o),x.b,x.c)},
jo(d,e){if(y.m.b(d))return A.mLH(d,this,e)
return this.ahf(d,e)},
jv(d,e){if(y.m.b(d))return A.mLH(this,d,e)
return this.ahg(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d4(e)!==B.aY(x))return!1
return e instanceof A.dL&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.D(e.c,x.c)&&B.bu(e.a,x.a)&&B.bu(e.b,x.b)},
ga9(d){var x=this,w=B.cZ(x.a),v=x.b
v=v==null?null:B.cZ(v)
return B.aI(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=B.a(["begin: "+x.d.N(0),"end: "+x.e.N(0),"colors: "+B.aA(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.aA(v))
w.push("tileMode: "+x.f.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"LinearGradient("+C.d.aF(w,", ")+")"}}
var z=a.updateTypes([])
A.lrN.prototype={
$1(d){return d<=this.a},
$S:58}
A.lmH.prototype={
$1(d){var x=this,w=B.y(A.n3O(x.a,x.b,d),A.n3O(x.c,x.d,d),x.e)
w.toString
return w},
$S:197}
A.foj.prototype={
$1(d){var x=B.y(null,d,this.a)
x.toString
return x},
$S:33};(function aliases(){var x=A.Jw.prototype
x.ahf=x.jo
x.ahg=x.jv})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a8,[A.hP9,A.Jw])
x(B.db,[A.lrN,A.lmH,A.foj])
w(A.dL,A.Jw)})()
B.cy(b.typeUniverse,JSON.parse('{"dL":{"Jw":[]}}'))
var y={o:B.L("f"),h:B.L("o<l>"),b:B.L("r"),m:B.L("dL?")}};
(a=>{a["nItMWDyipakpYZ/Ep6/swNe0yyo="]=a.current})($__dart_deferred_initializers__);