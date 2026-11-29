((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,E,B={
jMm(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.a6(f)
if(e==null)return d.a6(1-f)
x=D.jvW(d.a,d.A6(),e.a,e.A6(),f)
w=A.Fz(d.d,e.d,f)
w.toString
v=A.bu(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bu(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.Ib(w,v,u,s,x.a,x.b,t)},
aYS:function aYS(d){this.a=d},
Ib:function Ib(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
erV:function erV(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
E=c[91]
B=a.updateHolder(c[79],B)
D=c[252]
B.aYS.prototype={
arM(d,e){var x=this.a,w=Math.sin(x),v=1-Math.cos(x),u=d.gbE(),t=u.b,s=u.a,r=A.lo()
r.iP(w*t+v*s,-w*s+v*t,0,1)
r.a7q(x)
return r},
i(d,e){if(e==null)return!1
if(this===e)return!0
if(J.c0(e)!==A.aM(this))return!1
return e instanceof B.aYS&&e.a===this.a},
ga2(d){return C.i.ga2(this.a)},
D(d){return"GradientRotation(radians: "+A.t9(this.a)+")"}}
B.Ib.prototype={
yL(d,e){var x=this,w=x.d.P(e).EO(d),v=x.a,u=x.A6(),t=x.ahn(d,e)
$.H()
t=t!=null?A.Ot(t):null
t=new A.bDH(w,v,u,x.r,x.e,x.f,t)
t.Xh()
if(v.length!==u.length)A.O(A.hj('"colors" and "colorStops" arguments must have equal length.',null))
return t},
f3(d){return this.yL(d,null)},
a6(d){var x=this,w=x.a,v=A.aE(w).k("aY<1,e>")
w=A.aF(new A.aY(w,new B.erV(d),v),v.k("bS.E"))
return new B.Ib(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a5_(d){var x=this
return new B.Ib(x.d,x.e,x.f,x.r,A.e9(x.a.length,d,!1,y.o),x.b,x.c)},
iB(d,e){if(y.j.b(d))return B.jMm(d,this,e)
return this.a9r(d,e)},
iC(d,e){if(y.j.b(d))return B.jMm(this,d,e)
return this.a9s(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.c0(e)!==A.aM(x))return!1
return e instanceof B.Ib&&e.d.i(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.E(e.c,x.c)&&A.bM(e.a,x.a)&&A.bM(e.b,x.b)},
ga2(d){var x=this,w=A.cH(x.a),v=x.b
v=v==null?null:A.cH(v)
return A.aS(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
D(d){var x=this,w=A.a(["center: "+x.d.D(0),"startAngle: "+A.t9(x.e),"endAngle: "+A.t9(x.f),"colors: "+A.at(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.at(v))
w.push("tileMode: "+x.r.D(0))
v=x.c
if(v!=null)w.push("transform: "+v.D(0))
return"SweepGradient("+C.e.aL(w,", ")+")"}}
var z=a.updateTypes([])
B.erV.prototype={
$1(d){var x=A.C(null,d,this.a)
x.toString
return x},
$S:33};(function inheritance(){var x=a.inherit
x(B.aYS,E.bQb)
x(B.Ib,D.DF)
x(B.erV,A.ck)})()
A.bP(b.typeUniverse,JSON.parse('{"Ib":{"DF":[]}}'))
var y={o:A.G("e"),h:A.G("p<n>"),j:A.G("Ib?")}};
(a=>{a["gU63HZgBuSKD8+gEAEnLlcKM3IY="]=a.current})($__dart_deferred_initializers__);