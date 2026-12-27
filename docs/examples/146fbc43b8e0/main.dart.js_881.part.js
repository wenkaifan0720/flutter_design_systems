((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={ri:function ri(d,e,f){this.a=d
this.b=e
this.c=f},cCz:function cCz(d,e){this.a=d
this.b=e},Cr:function Cr(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},j7M:function j7M(d,e){this.a=d
this.b=e}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[239],B)
D=c[1496]
B.ri.prototype={
j(d,e){if(e==null)return!1
return e instanceof B.ri&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga9(d){return C.aT(this.a,this.b,this.c,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
V(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
B.cCz.prototype={
aa(){return"RawPageWindowShape."+this.b}}
B.Cr.prototype={
JD(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.eT5
x=A.r.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.blV
s=t&&e<=2*v+2*w+3
r=C.eV(e+2,s,!1,y.e)
q=new B.j7M(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.xa?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.d)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new B.ri(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new B.ri(u,u,!1):new B.ri(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof B.Cr)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.J(e.e,w.e)
return x},
ga9(d){var x=this
return C.aT(x.a,x.b,x.c,!0,x.e,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
V(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
var z=a.updateTypes([])
B.j7M.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:389};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.ac,[B.ri,B.Cr])
w(B.cCz,C.hb)
w(B.j7M,C.dV)})()
C.ci(b.typeUniverse,JSON.parse('{"cCz":{"at":[]}}'))
var y={d:C.N("n<ri>"),e:C.N("w")};(function constants(){var x=a.makeConstList
D.xa=new B.cCz(2,"stable")
D.Dx=new B.Cr(1,1,D.xa,null)
D.eT5=x([],y.d)
D.blV=new B.cCz(0,"compact")})()};
(a=>{a["5vRmDBFz/GLYa8OwGLxOAutWmLE="]=a.current})($__dart_deferred_initializers__);