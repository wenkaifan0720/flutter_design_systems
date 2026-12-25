((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={Db:function Db(d,e,f){this.a=d
this.b=e
this.c=f},dgD:function dgD(d,e){this.a=d
this.b=e},Pv:function Pv(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},hF0:function hF0(d,e){this.a=d
this.b=e}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[167],B)
D=c[1433]
B.Db.prototype={
j(d,e){if(e==null)return!1
return e instanceof B.Db&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
B.dgD.prototype={
a9(){return"RawPageWindowShape."+this.b}}
B.Pv.prototype={
a8B(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.egz
x=A.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b6x
s=t&&e<=2*v+2*w+3
r=C.ew(e+2,s,!1,y.e)
q=new B.hF0(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.Gb?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.d)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new B.Db(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new B.Db(u,u,!1):new B.Db(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof B.Pv)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.I(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
var z=a.updateTypes([])
B.hF0.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:365};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[B.Db,B.Pv])
w(B.dgD,C.fY)
w(B.hF0,C.dU)})()
var y={d:C.M("o<Db>"),e:C.M("y")};(function constants(){var x=a.makeConstList
D.Gb=new B.dgD(2,"stable")
D.a3r=new B.Pv(1,1,D.Gb,null)
D.egz=x([],y.d)
D.b6x=new B.dgD(0,"compact")})()};
(a=>{a["HeaJskogNQPCaQ3P2pYFWC3o2bw="]=a.current})($__dart_deferred_initializers__);