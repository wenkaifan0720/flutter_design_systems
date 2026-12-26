((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={Dy:function Dy(d,e,f){this.a=d
this.b=e
this.c=f},djx:function djx(d,e){this.a=d
this.b=e},Qh:function Qh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},hJ0:function hJ0(d,e){this.a=d
this.b=e}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[167],B)
D=c[1446]
B.Dy.prototype={
j(d,e){if(e==null)return!1
return e instanceof B.Dy&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga9(d){return C.aO(this.a,this.b,this.c,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
O(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
B.djx.prototype={
a8(){return"RawPageWindowShape."+this.b}}
B.Qh.prototype={
a9S(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.eiI
x=A.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b7v
s=t&&e<=2*v+2*w+3
r=C.ex(e+2,s,!1,y.e)
q=new B.hJ0(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.GX?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.d)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new B.Dy(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new B.Dy(u,u,!1):new B.Dy(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof B.Qh)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.I(e.e,w.e)
return x},
ga9(d){var x=this
return C.aO(x.a,x.b,x.c,!0,x.e,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
O(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
var z=a.updateTypes([])
B.hJ0.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:329};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[B.Dy,B.Qh])
w(B.djx,C.fU)
w(B.hJ0,C.dQ)})()
var y={d:C.M("o<Dy>"),e:C.M("x")};(function constants(){var x=a.makeConstList
D.GX=new B.djx(2,"stable")
D.a40=new B.Qh(1,1,D.GX,null)
D.eiI=x([],y.d)
D.b7v=new B.djx(0,"compact")})()};
(a=>{a["XSHK0uhoESleqo4vIsTzijMYvaI="]=a.current})($__dart_deferred_initializers__);