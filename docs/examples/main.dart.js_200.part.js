((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
jVA(d,e,f){var x,w,v,u,t
if(f<=C.e.gag(e))return C.e.gag(d)
if(f>=C.e.gb0(e))return C.e.gb0(d)
x=C.e.Bp(e,new A.iNw(f))
w=d[x]
v=x+1
u=d[v]
t=e[x]
t=B.C(w,u,(f-t)/(e[v]-t))
t.toString
return t},
jvW(d,e,f,g,h){var x,w,v=D.c2X(null,null,y.b)
v.C(0,e)
v.C(0,g)
x=B.aF(v,v.$ti.c)
x.$flags=1
w=x
x=B.aE(w).k("aY<1,e>")
x=B.aF(new B.aY(w,new A.iKq(d,e,f,g,h),x),x.k("bS.E"))
x.$flags=1
return new A.f0d(x,w)},
jII(d,e,f){var x,w,v,u,t
if(d==e)return d
if(d==null)return e.a6(f)
if(e==null)return d.a6(1-f)
x=A.jvW(d.a,d.A6(),e.a,e.A6(),f)
w=B.Fz(d.d,e.d,f)
w.toString
v=B.Fz(d.e,e.e,f)
v.toString
u=f<0.5
t=u?d.f:e.f
u=u?d.c:e.c
return new A.de(w,v,t,x.a,x.b,u)},
f0d:function f0d(d,e){this.a=d
this.b=e},
iNw:function iNw(d){this.a=d},
iKq:function iKq(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
DF:function DF(){},
de:function de(d,e,f,g,h,i){var _=this
_.d=d
_.e=e
_.f=f
_.a=g
_.b=h
_.c=i},
dXn:function dXn(d){this.a=d}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[252],A)
D=c[296]
A.f0d.prototype={}
A.DF.prototype={
A6(){var x,w,v,u=this.b
if(u!=null)return u
u=this.a.length
x=1/(u-1)
w=J.QH(u,y.b)
for(v=0;v<u;++v)w[v]=v*x
return w},
iB(d,e){if(d==null)return this.a6(e)
return null},
iC(d,e){if(d==null)return this.a6(1-e)
return null},
ahn(d,e){var x=this.c
if(x==null)x=null
else x=x.arM(d,e).a
return x}}
A.de.prototype={
yL(d,e){var x=this
return B.nW(x.d.P(e).EO(d),x.e.P(e).EO(d),x.a,x.A6(),x.f,x.ahn(d,e))},
f3(d){return this.yL(d,null)},
a6(d){var x=this,w=x.a,v=B.aE(w).k("aY<1,e>")
w=B.aF(new B.aY(w,new A.dXn(d),v),v.k("bS.E"))
return new A.de(x.d,x.e,x.f,w,x.b,x.c)},
a5_(d){var x=this
return new A.de(x.d,x.e,x.f,B.e9(x.a.length,d,!1,y.o),x.b,x.c)},
iB(d,e){if(y.m.b(d))return A.jII(d,this,e)
return this.a9r(d,e)},
iC(d,e){if(y.m.b(d))return A.jII(this,d,e)
return this.a9s(d,e)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
if(J.c0(e)!==B.aM(x))return!1
return e instanceof A.de&&e.d.i(0,x.d)&&e.e.i(0,x.e)&&e.f===x.f&&J.E(e.c,x.c)&&B.bM(e.a,x.a)&&B.bM(e.b,x.b)},
ga2(d){var x=this,w=B.cH(x.a),v=x.b
v=v==null?null:B.cH(v)
return B.aS(x.d,x.e,x.f,x.c,w,v,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
D(d){var x=this,w=B.a(["begin: "+x.d.D(0),"end: "+x.e.D(0),"colors: "+B.at(x.a)],y.h),v=x.b
if(v!=null)w.push("stops: "+B.at(v))
w.push("tileMode: "+x.f.D(0))
v=x.c
if(v!=null)w.push("transform: "+v.D(0))
return"LinearGradient("+C.e.aL(w,", ")+")"}}
var z=a.updateTypes([])
A.iNw.prototype={
$1(d){return d<=this.a},
$S:50}
A.iKq.prototype={
$1(d){var x=this,w=B.C(A.jVA(x.a,x.b,d),A.jVA(x.c,x.d,d),x.e)
w.toString
return w},
$S:185}
A.dXn.prototype={
$1(d){var x=B.C(null,d,this.a)
x.toString
return x},
$S:33};(function aliases(){var x=A.DF.prototype
x.a9r=x.iB
x.a9s=x.iC})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.a0,[A.f0d,A.DF])
x(B.ck,[A.iNw,A.iKq,A.dXn])
w(A.de,A.DF)})()
B.bP(b.typeUniverse,JSON.parse('{"de":{"DF":[]}}'))
var y={o:B.G("e"),h:B.G("p<n>"),b:B.G("q"),m:B.G("de?")}};
(a=>{a["mP9fNZcq42PcDirThI2Mb87IOjk="]=a.current})($__dart_deferred_initializers__);