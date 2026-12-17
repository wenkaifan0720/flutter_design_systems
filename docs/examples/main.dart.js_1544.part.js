((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,B,C={
nJ8(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=D.niV(d.a,d.EL(),e.a,e.EL(),f)
w=A.FH(d.d,e.d,f)
w.toString
v=A.bm(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bm(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new C.M2(w,v,u,s,x.a,x.b,t)},
M2:function M2(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
hw2:function hw2(d){this.a=d}},E,D
J=c[1]
A=c[0]
B=c[2]
C=a.updateHolder(c[129],C)
E=c[1323]
D=c[337]
C.M2.prototype={
Do(d,e){var x=this,w=x.d.a_(e).An(d),v=x.a,u=x.EL(),t=x.at6(d,e)
$.B()
t=t!=null?A.WF(t):null
t=new A.cxl(w,v,u,x.r,x.e,x.f,t)
t.a4B()
if(v.length!==u.length)A.M(A.jd('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dS(d){return this.Do(d,null)},
Z(d){var x=this,w=x.a,v=A.aM(w).l("b2<1,f>")
w=A.aL(new A.b2(w,new C.hw2(d),v),v.l("cp.E"))
return new C.M2(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a1j(d){var x=this
return new C.M2(x.d,x.e,x.f,x.r,A.eF(x.a.length,d,!1,y.o),x.b,x.c)},
jF(d,e){if(y.j.b(d))return C.nJ8(d,this,e)
return this.ajf(d,e)},
jM(d,e){if(y.j.b(d))return C.nJ8(this,d,e)
return this.ajg(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d9(e)!==A.b_(x))return!1
return e instanceof C.M2&&e.d.i(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.G(e.c,x.c)&&A.bt(e.a,x.a)&&A.bt(e.b,x.b)},
ga7(d){var x=this,w=A.d2(x.a),v=x.b
v=v==null?null:A.d2(v)
return A.aH(x.d,x.e,x.f,x.r,x.c,w,v,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Bo(x.e),"endAngle: "+A.Bo(x.f),"colors: "+A.aC(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aC(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+B.d.aC(w,", ")+")"}}
var z=a.updateTypes([])
C.hw2.prototype={
$1(d){var x=A.z(null,d,this.a)
x.toString
return x},
$S:35};(function inheritance(){var x=a.inherit
x(C.M2,D.KY)
x(C.hw2,A.d7)})()
A.cy(b.typeUniverse,JSON.parse('{"M2":{"KY":[]}}'))
var y={o:A.L("f"),h:A.L("o<l>"),j:A.L("M2?")};(function constants(){E.QY=new A.f(0.1803921568627451,1,1,1,B.e)})()};
(a=>{a["Z5Aw8aE9UblOu2TAZM4l5oh601E="]=a.current})($__dart_deferred_initializers__);