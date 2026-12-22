((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
pW5(d,e,f,g,h,i,j){return new B.Mj(d,g,f,i,e,h,j)},
p7h(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oCo(d.a,d.GO(),e.a,e.GO(),f)
w=A.HZ(d.d,e.d,f)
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
return new B.Mj(w,v,u,s,x.a,x.b,t)},
Mj:function Mj(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
hZ6:function hZ6(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[144],B)
D=c[352]
B.Mj.prototype={
Fd(d,e){var x=this,w=x.d.a4(e).C4(d),v=x.a,u=x.GO(),t=x.aAX(d,e)
$.C()
t=t!=null?A.Un(t):null
t=new A.cNj(w,v,u,x.r,x.e,x.f,t)
t.a9H()
if(v.length!==u.length)A.N(A.jR('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dZ(d){return this.Fd(d,null)},
W(d){var x=this,w=x.a,v=A.aO(w).m("ba<1,f>")
w=A.aL(new A.ba(w,new B.hZ6(d),v),v.m("cl.E"))
return new B.Mj(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a5Z(d){var x=this
return new B.Mj(x.d,x.e,x.f,x.r,A.eJ(x.a.length,d,!1,y.o),x.b,x.c)},
ka(d,e){if(y.j.b(d))return B.p7h(d,this,e)
return this.apT(d,e)},
kj(d,e){if(y.j.b(d))return B.p7h(this,d,e)
return this.apU(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dl(e)!==A.b8(x))return!1
return e instanceof B.Mj&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.H(e.c,x.c)&&A.bx(e.a,x.a)&&A.bx(e.b,x.b)},
ga8(d){var x=this,w=A.da(x.a),v=x.b
v=v==null?null:A.da(v)
return A.aM(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.C3(x.e),"endAngle: "+A.C3(x.f),"colors: "+A.aH(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aH(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
B.hZ6.prototype={
$1(d){var x=A.F(null,d,this.a)
x.toString
return x},
$S:39};(function inheritance(){var x=a.inherit
x(B.Mj,D.O_)
x(B.hZ6,A.d6)})()
A.cA(b.typeUniverse,JSON.parse('{"Mj":{"O_":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("Mj?")}};
(a=>{a["FNy8dMLrpm9Sxk/xdoaXaKMYXgs="]=a.current})($__dart_deferred_initializers__);