((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={oa:function oa(d,e,f){this.a=d
this.b=e
this.c=f},d0z:function d0z(d,e){this.a=d
this.b=e},yL:function yL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},kCm:function kCm(d,e){this.a=d
this.b=e}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[207],B)
D=c[571]
B.oa.prototype={
i(d,e){if(e==null)return!1
return e instanceof B.oa&&e.a===this.a&&e.b===this.b&&e.c===this.c},
gae(d){return C.aU(this.a,this.b,this.c,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b)},
Y(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
B.d0z.prototype={
aa(){return"RawPageWindowShape."+this.b}}
B.yL.prototype={
Go(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.fGK
x=A.v.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.bA7
s=t&&e<=2*v+2*w+3
r=C.fc(e+2,s,!1,y.e)
q=new B.kCm(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.uC?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.d)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new B.oa(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new B.oa(u,u,!1):new B.oa(u,l-1,!0))
k=l+1
m=k}return n},
i(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof B.yL)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.J(e.e,w.e)
return x},
gae(d){var x=this
return C.aU(x.a,x.b,x.c,!0,x.e,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b,A.b)},
Y(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
var z=a.updateTypes([])
B.kCm.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:396};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.ah,[B.oa,B.yL])
w(B.d0z,C.fB)
w(B.kCm,C.ep)})()
C.cL(b.typeUniverse,JSON.parse('{"d0z":{"aq":[]}}'))
var y={d:C.O("n<oa>"),e:C.O("z")};(function constants(){var x=a.makeConstList
D.uC=new B.d0z(2,"stable")
D.zh=new B.yL(1,1,D.uC,null)
D.fGK=x([],y.d)
D.bA7=new B.d0z(0,"compact")
D.xX=new C.a1("Files unavailable",null,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)})()};
(a=>{a["V77bLd7f/I7cuUYFA1kRVacr4tg="]=a.current})($__dart_deferred_initializers__);