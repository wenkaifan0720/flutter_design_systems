((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
bjh(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jM8(0,w,i)
if(!(x<1))break;++w}return new A.Jh(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jM8(r,q,i)
if(t===v)break
s=E.aDr(t)
r=C.aDC(Math.floor(r/t)*t,s)
q=C.aDC(Math.ceil(q/t)*t,s)}return new A.Jh(r,q,null,h,d)},
jM8(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d9(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aDC(x*t,Math.max(0,-u))},
ciM:function ciM(){},
Jh:function Jh(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[253]
A=a.updateHolder(c[251],A)
E=c[277]
C=c[312]
A.ciM.prototype={}
A.Jh.prototype={
h1(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
DL(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mW(p,r.h1(0,p),C.cf(p,C.bO(d.gaP()),null,null),E.aDr(p))],y.d)
x=A.jM8(p,q,e)
w=E.aDr(x)
v=D.i.f3(p/x-1e-9)
u=D.i.d9(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aDC(t*x,w)
q.push(new F.mW(s,r.h1(0,s),C.cf(s,C.bO(d.gaP()),w,null),w))}return q},
jr(d){return this.DL(d,5)},
I(d){var x=this
return"RawLinearScale("+B.ay(x.c)+"\u2013"+B.ay(x.d)+" \u2192 "+B.ay(x.a)+"\u2013"+B.ay(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.ciM,B.a0)
x(A.Jh,A.ciM)})()
var y={d:B.K("p<mW>")}};
(a=>{a["t680Ro44c2f+5zk8QX409VX71hQ="]=a.current})($__dart_deferred_initializers__);