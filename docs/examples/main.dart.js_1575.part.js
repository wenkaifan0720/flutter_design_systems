((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
o9U(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.Z(f)
if(e==null)return d.Z(1-f)
x=D.nIC(d.a,d.Fl(),e.a,e.Fl(),f)
w=A.Gm(d.d,e.d,f)
w.toString
v=A.bq(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bq(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.Nb(w,v,u,s,x.a,x.b,t)},
b7E:function b7E(d){this.a=d},
Nb:function Nb(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
hD9:function hD9(d){this.a=d}},E,F,D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[128],B)
E=c[1294]
F=c[142]
D=c[323]
B.b7E.prototype={
aiZ(d,e){var x=this.a,w=Math.sin(x),v=1-Math.cos(x),u=d.gb6(),t=u.b,s=u.a,r=A.kk()
r.je(w*t+v*s,-w*s+v*t,0,1)
r.aiA(x)
return r},
j(d,e){if(e==null)return!1
if(this===e)return!0
if(J.d8(e)!==A.b2(this))return!1
return e instanceof B.b7E&&e.a===this.a},
ga7(d){return C.i.ga7(this.a)},
N(d){return"GradientRotation(radians: "+A.AO(this.a)+")"}}
B.Nb.prototype={
DY(d,e){var x=this,w=x.d.a2(e).B_(d),v=x.a,u=x.Fl(),t=x.auT(d,e)
$.E()
t=t!=null?A.Yq(t):null
t=new A.cBw(w,v,u,x.r,x.e,x.f,t)
t.a5Q()
if(v.length!==u.length)A.N(A.jm('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dY(d){return this.DY(d,null)},
Z(d){var x=this,w=x.a,v=A.aN(w).l("b5<1,f>")
w=A.aM(new A.b5(w,new B.hD9(d),v),v.l("cw.E"))
return new B.Nb(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a2u(d){var x=this
return new B.Nb(x.d,x.e,x.f,x.r,A.eK(x.a.length,d,!1,y.o),x.b,x.c)},
jL(d,e){if(y.j.b(d))return B.o9U(d,this,e)
return this.akO(d,e)},
jV(d,e){if(y.j.b(d))return B.o9U(this,d,e)
return this.akP(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.d8(e)!==A.b2(x))return!1
return e instanceof B.Nb&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.H(e.c,x.c)&&A.bA(e.a,x.a)&&A.bA(e.b,x.b)},
ga7(d){var x=this,w=A.d5(x.a),v=x.b
v=v==null?null:A.d5(v)
return A.aJ(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.AO(x.e),"endAngle: "+A.AO(x.f),"colors: "+A.aD(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aD(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.aD(w,", ")+")"}}
var z=a.updateTypes([])
B.hD9.prototype={
$1(d){var x=A.A(null,d,this.a)
x.toString
return x},
$S:37};(function inheritance(){var x=a.inherit
x(B.b7E,F.bIi)
x(B.Nb,D.M_)
x(B.hD9,A.dc)})()
A.cF(b.typeUniverse,JSON.parse('{"Nb":{"M_":[]}}'))
var y={o:A.L("f"),h:A.L("o<l>"),j:A.L("Nb?")};(function constants(){E.Ro=new A.f(0.1803921568627451,1,1,1,C.e)})()};
(a=>{a["pRb+6ZSma3MqcRTsqAP7uhTMrGI="]=a.current})($__dart_deferred_initializers__);