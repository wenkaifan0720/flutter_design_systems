((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
biN(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jEN(0,w,i)
if(!(x<1))break;++w}return new A.Jk(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jEN(r,q,i)
if(t===v)break
s=E.aD9(t)
r=C.aDl(Math.floor(r/t)*t,s)
q=C.aDl(Math.ceil(q/t)*t,s)}return new A.Jk(r,q,null,h,d)},
jEN(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d4(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aDl(x*t,Math.max(0,-u))},
chT:function chT(){},
Jk:function Jk(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[252]
A=a.updateHolder(c[250],A)
E=c[273]
C=c[310]
A.chT.prototype={}
A.Jk.prototype={
h7(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
DE(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mS(p,r.h7(0,p),C.cm(p,C.bO(d.gaP()),null,null),E.aD9(p))],y.d)
x=A.jEN(p,q,e)
w=E.aD9(x)
v=D.i.eR(p/x-1e-9)
u=D.i.d4(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aDl(t*x,w)
q.push(new F.mS(s,r.h7(0,s),C.cm(s,C.bO(d.gaP()),w,null),w))}return q},
jt(d){return this.DE(d,5)},
H(d){var x=this
return"RawLinearScale("+B.au(x.c)+"\u2013"+B.au(x.d)+" \u2192 "+B.au(x.a)+"\u2013"+B.au(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.chT,B.X)
x(A.Jk,A.chT)})()
var y={d:B.I("p<mS>")}};
(a=>{a["MQKTim8hQaXvZ+CJFTbpZKb7A6E="]=a.current})($__dart_deferred_initializers__);