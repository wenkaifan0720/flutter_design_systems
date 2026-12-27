((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,A,B={tc:function tc(d,e,f){this.a=d
this.b=e
this.c=f},cNk:function cNk(d,e){this.a=d
this.b=e},DC:function DC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},jJd:function jJd(d,e){this.a=d
this.b=e}},D
J=c[1]
C=c[0]
A=c[2]
B=a.updateHolder(c[239],B)
D=c[1558]
B.tc.prototype={
j(d,e){if(e==null)return!1
return e instanceof B.tc&&e.a===this.a&&e.b===this.b&&e.c===this.c},
gaa(d){return C.aZ(this.a,this.b,this.c,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
W(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
B.cNk.prototype={
ab(){return"RawPageWindowShape."+this.b}}
B.DC.prototype={
KD(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.f5i
x=A.w.D(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.bpF
s=t&&e<=2*v+2*w+3
r=C.f2(e+2,s,!1,y.e)
q=new B.jJd(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.y3?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.d)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new B.tc(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new B.tc(u,u,!1):new B.tc(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof B.DC)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.L(e.e,w.e)
return x},
gaa(d){var x=this
return C.aZ(x.a,x.b,x.c,!0,x.e,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a,A.a)},
W(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
var z=a.updateTypes([])
B.jJd.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:414};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.ag,[B.tc,B.DC])
w(B.cNk,C.hu)
w(B.jJd,C.e9)})()
C.cB(b.typeUniverse,JSON.parse('{"cNk":{"aw":[]}}'))
var y={d:C.Q("o<tc>"),e:C.Q("y")};(function constants(){var x=a.makeConstList
D.y3=new B.cNk(2,"stable")
D.Eq=new B.DC(1,1,D.y3,null)
D.f5i=x([],y.d)
D.bpF=new B.cNk(0,"compact")})()};
(a=>{a["PHhOwhjE4NaPjTa3QUAcLdD6j7Y="]=a.current})($__dart_deferred_initializers__);