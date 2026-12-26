((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
qrE(d,e,f,g,h,i,j){return new B.NF(d,g,f,i,e,h,j)},
pBD(d,e,f){var x,w,v,u,t,s
if(d==e)return d
if(d==null)return e.W(f)
if(e==null)return d.W(1-f)
x=D.p4D(d.a,d.Ih(),e.a,e.Ih(),f)
w=A.J8(d.d,e.d,f)
w.toString
v=A.br(d.e,e.e,f)
v.toString
v=Math.max(0,v)
u=A.br(d.f,e.f,f)
u.toString
u=Math.max(0,u)
t=f<0.5
s=t?d.r:e.r
t=t?d.c:e.c
return new B.NF(w,v,u,s,x.a,x.b,t)},
NF:function NF(d,e,f,g,h,i,j){var _=this
_.d=d
_.e=e
_.f=f
_.r=g
_.a=h
_.b=i
_.c=j},
ibC:function ibC(d){this.a=d}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[147],B)
D=c[370]
B.NF.prototype={
GG(d,e){var x=this,w=x.d.a6(e).C8(d),v=x.a,u=x.Ih(),t=x.aG5(d,e)
$.C()
t=t!=null?A.Wd(t):null
t=new A.cV3(w,v,u,x.r,x.e,x.f,t)
t.adv()
if(v.length!==u.length)A.O(A.k6('"colors" and "colorStops" arguments must have equal length.',null))
return t},
e3(d){return this.GG(d,null)},
W(d){var x=this,w=x.a,v=A.aP(w).m("b8<1,f>")
w=A.aL(new A.b8(w,new B.ibC(d),v),v.m("ca.E"))
return new B.NF(x.d,x.e,x.f,x.r,w,x.b,x.c)},
a9j(d){var x=this
return new B.NF(x.d,x.e,x.f,x.r,A.ex(x.a.length,d,!1,y.o),x.b,x.c)},
kn(d,e){if(y.j.b(d))return B.pBD(d,this,e)
return this.auj(d,e)},
ky(d,e){if(y.j.b(d))return B.pBD(this,d,e)
return this.auk(d,e)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.dr(e)!==A.b2(x))return!1
return e instanceof B.NF&&e.d.j(0,x.d)&&e.e===x.e&&e.f===x.f&&e.r===x.r&&J.I(e.c,x.c)&&A.bv(e.a,x.a)&&A.bv(e.b,x.b)},
ga9(d){var x=this,w=A.de(x.a),v=x.b
v=v==null?null:A.de(v)
return A.aO(x.d,x.e,x.f,x.r,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
O(d){var x=this,w=A.a(["center: "+x.d.O(0),"startAngle: "+A.CO(x.e),"endAngle: "+A.CO(x.f),"colors: "+A.aK(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+A.aK(v))
w.push("tileMode: "+x.r.O(0))
v=x.c
if(v!=null)w.push("transform: "+v.O(0))
return"SweepGradient("+C.d.aq(w,", ")+")"}}
var z=a.updateTypes([])
B.ibC.prototype={
$1(d){var x=A.E(null,d,this.a)
x.toString
return x},
$S:39};(function inheritance(){var x=a.inherit
x(B.NF,D.Px)
x(B.ibC,A.d6)})()
A.cs(b.typeUniverse,JSON.parse('{"NF":{"Px":[]}}'))
var y={o:A.M("f"),h:A.M("o<m>"),j:A.M("NF?")}};
(a=>{a["dki/bdCW2VPuKH6T37Kz5oyj+MA="]=a.current})($__dart_deferred_initializers__);