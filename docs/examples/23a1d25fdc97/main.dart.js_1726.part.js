((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
qke(d,e,f,g,h,i,j){return new B.N7(d,g,f,i,e,h,j)},
pux(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oZb(d.a,d.HD(),e.a,e.HD(),f)
w=A.IJ(d.d,e.d,f)
w.toString
v=A.bs(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bs(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.N7(w,v,u,s,x.a,x.b,t)},
N7:function N7(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
i8y:function i8y(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[146],B)
D=c[366]
B.N7.prototype={
Ga(d,e){var x=this,w=x.d.a6(e).BI(d),v=x.a,u=x.HD(),t=x.aEB(d,e)
$.B()
t=t!=null?A.VG(t):null
t=new A.cSu(w,v,u,x.r,x.e,x.f,t)
t.aci()
if(v.length!==u.length)A.N(A.k2('"colors" and "colorStops" arguments must have equal length.',null))
return t},
e2(d){return this.Ga(d,null)},
W(d){var x=this,w=x.a,v=A.aP(w).m("b7<1,f>")
w=A.aL(new A.b7(w,new B.i8y(d),v),v.m("cb.E"))
return new B.N7(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a87(d){var x=this
return new B.N7(x.d,x.e,x.f,x.r,A.ev(x.a.length,d,!1,y.o),x.b,x.c)},
kl(d,e){if(y.j.b(d))return B.pux(d,this,e)
return this.asZ(d,e)},
kw(d,e){if(y.j.b(d))return B.pux(this,d,e)
return this.at_(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dq(e)!==A.b4(x))return!1
return e instanceof B.N7&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bu(e.a,x.a)&&A.bu(e.b,x.b)},
ga8(d){var x=this,w=A.de(x.a),v=x.b
v=v==null?null:A.de(v)
return A.aO(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x=this,w=A.a(["center: "+x.d.O(0),"startAngle: "+A.Cx(x.e),"endAngle: "+A.Cx(x.f),"colors: "+A.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aK(v))
w.push("tileMode: "+x.r.O(0))
v=x.c
if(v!=null)w.push("transform: "+v.O(0))
return"SweepGradient("+C.d.ap(w,", ")+")"}}
var z=a.updateTypes([])
B.i8y.prototype={
$1(d){var x=A.E(null,d,this.a)
x.toString
return x},
$S:40};(function inheritance(){var x=a.inherit
x(B.N7,D.OV)
x(B.i8y,A.d5)})()
A.cv(b.typeUniverse,JSON.parse('{"N7":{"OV":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("N7?")}};
(a=>{a["7ItGnZdofR7DGpSXY7/c5J3q7sE="]=a.current})($__dart_deferred_initializers__);