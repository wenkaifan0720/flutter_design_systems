((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
qhn(d,e,f,g,h,i,j){return new B.N_(d,g,f,i,e,h,j)},
ps5(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oWT(d.a,d.Hz(),e.a,e.Hz(),f)
w=A.IE(d.d,e.d,f)
w.toString
v=A.bt(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.bt(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.N_(w,v,u,s,x.a,x.b,t)},
N_:function N_(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
i7j:function i7j(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[146],B)
D=c[362]
B.N_.prototype={
G7(d,e){var x=this,w=x.d.a5(e).BA(d),v=x.a,u=x.Hz(),t=x.aEn(d,e)
$.B()
t=t!=null?A.Vx(t):null
t=new A.cRR(w,v,u,x.r,x.e,x.f,t)
t.acc()
if(v.length!==u.length)A.N(A.k2('"colors" and "colorStops" arguments must have equal length.',null))
return t},
e2(d){return this.G7(d,null)},
W(d){var x=this,w=x.a,v=A.aP(w).m("b7<1,f>")
w=A.aL(new A.b7(w,new B.i7j(d),v),v.m("cb.E"))
return new B.N_(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a81(d){var x=this
return new B.N_(x.d,x.e,x.f,x.r,A.ew(x.a.length,d,!1,y.o),x.b,x.c)},
kj(d,e){if(y.j.b(d))return B.ps5(d,this,e)
return this.asN(d,e)},
kt(d,e){if(y.j.b(d))return B.ps5(this,d,e)
return this.asO(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dn(e)!==A.b4(x))return!1
return e instanceof B.N_&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bu(e.a,x.a)&&A.bu(e.b,x.b)},
ga8(d){var x=this,w=A.dc(x.a),v=x.b
v=v==null?null:A.dc(v)
return A.aM(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Co(x.e),"endAngle: "+A.Co(x.f),"colors: "+A.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aK(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.ao(w,", ")+")"}}
var z=a.updateTypes([])
B.i7j.prototype={
$1(d){var x=A.E(null,d,this.a)
x.toString
return x},
$S:39};(function inheritance(){var x=a.inherit
x(B.N_,D.OM)
x(B.i7j,A.d7)})()
A.cv(b.typeUniverse,JSON.parse('{"N_":{"OM":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("N_?")}};
(a=>{a["wWwH0wLtAprPEwVI8KxN3FlKzIY="]=a.current})($__dart_deferred_initializers__);