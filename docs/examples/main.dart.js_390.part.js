((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
biN(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jIU(0,w,i)
if(!(x<1))break;++w}return new A.J8(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jIU(r,q,i)
if(t===v)break
s=E.aD4(t)
r=C.aDf(Math.floor(r/t)*t,s)
q=C.aDf(Math.ceil(q/t)*t,s)}return new A.J8(r,q,null,h,d)},
jIU(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d9(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aDf(x*t,Math.max(0,-u))},
ci7:function ci7(){},
J8:function J8(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[252]
A=a.updateHolder(c[250],A)
E=c[277]
C=c[311]
A.ci7.prototype={}
A.J8.prototype={
h1(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
DI(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mR(p,r.h1(0,p),C.cf(p,C.bO(d.gaO()),null,null),E.aD4(p))],y.d)
x=A.jIU(p,q,e)
w=E.aD4(x)
v=D.i.f1(p/x-1e-9)
u=D.i.d9(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aDf(t*x,w)
q.push(new F.mR(s,r.h1(0,s),C.cf(s,C.bO(d.gaO()),w,null),w))}return q},
jq(d){return this.DI(d,5)},
I(d){var x=this
return"RawLinearScale("+B.ax(x.c)+"\u2013"+B.ax(x.d)+" \u2192 "+B.ax(x.a)+"\u2013"+B.ax(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.ci7,B.a0)
x(A.J8,A.ci7)})()
var y={d:B.K("p<mR>")}};
(a=>{a["XL8aeQhg/DZURvlmBiU7rtWv1qI="]=a.current})($__dart_deferred_initializers__);