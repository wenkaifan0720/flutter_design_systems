((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
q4Z(d,e,f,g,h,i,j){return new B.MH(d,g,f,i,e,h,j)},
pgC(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.oLt(d.a,d.GY(),e.a,e.GY(),f)
w=A.If(d.d,e.d,f)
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
return new B.MH(w,v,u,s,x.a,x.b,t)},
MH:function MH(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
i1c:function i1c(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[145],B)
D=c[356]
B.MH.prototype={
Fo(d,e){var x=this,w=x.d.a4(e).B2(d),v=x.a,u=x.GY(),t=x.aBE(d,e)
$.C()
t=t!=null?A.UR(t):null
t=new A.cPk(w,v,u,x.r,x.e,x.f,t)
t.aag()
if(v.length!==u.length)A.N(A.jT('"colors" and "colorStops" arguments must have equal length.',null))
return t},
dZ(d){return this.Fo(d,null)},
W(d){var x=this,w=x.a,v=A.aO(w).m("ba<1,f>")
w=A.aL(new A.ba(w,new B.i1c(d),v),v.m("cc.E"))
return new B.MH(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a6n(d){var x=this
return new B.MH(x.d,x.e,x.f,x.r,A.eJ(x.a.length,d,!1,y.o),x.b,x.c)},
ke(d,e){if(y.j.b(d))return B.pgC(d,this,e)
return this.aqw(d,e)},
ko(d,e){if(y.j.b(d))return B.pgC(this,d,e)
return this.aqx(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dm(e)!==A.b8(x))return!1
return e instanceof B.MH&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.H(e.c,x.c)&&A.bA(e.a,x.a)&&A.bA(e.b,x.b)},
ga8(d){var x=this,w=A.dc(x.a),v=x.b
v=v==null?null:A.dc(v)
return A.aM(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x=this,w=A.a(["center: "+x.d.N(0),"startAngle: "+A.Cf(x.e),"endAngle: "+A.Cf(x.f),"colors: "+A.aJ(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aJ(v))
w.push("tileMode: "+x.r.N(0))
v=x.c
if(v!=null)w.push("transform: "+v.N(0))
return"SweepGradient("+C.d.an(w,", ")+")"}}
var z=a.updateTypes([])
B.i1c.prototype={
$1(d){var x=A.F(null,d,this.a)
x.toString
return x},
$S:40};(function inheritance(){var x=a.inherit
x(B.MH,D.Op)
x(B.i1c,A.d7)})()
A.cw(b.typeUniverse,JSON.parse('{"MH":{"Op":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("MH?")}};
(a=>{a["xU0CGfSy5KkUqVQizF8r9JG3Abg="]=a.current})($__dart_deferred_initializers__);