((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
qiS(d,e,f,g,h,i,j){return new B.N3(d,g,f,i,e,h,j)},
ptg(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oY1(d.a,d.HB(),e.a,e.HB(),f)
w=A.IF(d.d,e.d,f)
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
return new B.N3(w,v,u,s,x.a,x.b,t)},
N3:function N3(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
i7U:function i7U(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[146],B)
D=c[366]
B.N3.prototype={
G8(d,e){var x=this,w=x.d.a5(e).BD(d),v=x.a,u=x.HB(),t=x.aEp(d,e)
$.B()
t=t!=null?A.Vy(t):null
t=new A.cSc(w,v,u,x.r,x.e,x.f,t)
t.acc()
if(v.length!==u.length)A.N(A.k3('"colors" and "colorStops" arguments must have equal length.',null))
return t},
e2(d){return this.G8(d,null)},
W(d){var x=this,w=x.a,v=A.aP(w).m("b7<1,f>")
w=A.aL(new A.b7(w,new B.i7U(d),v),v.m("cd.E"))
return new B.N3(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a81(d){var x=this
return new B.N3(x.d,x.e,x.f,x.r,A.ev(x.a.length,d,!1,y.o),x.b,x.c)},
kk(d,e){if(y.j.b(d))return B.ptg(d,this,e)
return this.asP(d,e)},
kv(d,e){if(y.j.b(d))return B.ptg(this,d,e)
return this.asQ(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dp(e)!==A.b3(x))return!1
return e instanceof B.N3&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bu(e.a,x.a)&&A.bu(e.b,x.b)},
ga8(d){var x=this,w=A.dd(x.a),v=x.b
v=v==null?null:A.dd(v)
return A.aO(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Ct(x.e),"endAngle: "+A.Ct(x.f),"colors: "+A.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aK(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.ao(w,", ")+")"}}
var z=a.updateTypes([])
B.i7U.prototype={
$1(d){var x=A.E(null,d,this.a)
x.toString
return x},
$S:37};(function inheritance(){var x=a.inherit
x(B.N3,D.OQ)
x(B.i7U,A.d5)})()
A.cv(b.typeUniverse,JSON.parse('{"N3":{"OQ":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("N3?")}};
(a=>{a["td7En7rCIzDrFp59G0cj8j90Hs4="]=a.current})($__dart_deferred_initializers__);