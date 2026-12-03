((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
biH(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jDy(0,w,i)
if(!(x<1))break;++w}return new A.Jc(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jDy(r,q,i)
if(t===v)break
s=E.aCQ(t)
r=C.aD1(Math.floor(r/t)*t,s)
q=C.aD1(Math.ceil(q/t)*t,s)}return new A.Jc(r,q,null,h,d)},
jDy(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d4(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aD1(x*t,Math.max(0,-u))},
chK:function chK(){},
Jc:function Jc(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[251]
A=a.updateHolder(c[249],A)
E=c[272]
C=c[309]
A.chK.prototype={}
A.Jc.prototype={
h7(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
DD(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mR(p,r.h7(0,p),C.ck(p,C.bO(d.gaP()),null,null),E.aCQ(p))],y.d)
x=A.jDy(p,q,e)
w=E.aCQ(x)
v=D.i.eR(p/x-1e-9)
u=D.i.d4(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aD1(t*x,w)
q.push(new F.mR(s,r.h7(0,s),C.ck(s,C.bO(d.gaP()),w,null),w))}return q},
jt(d){return this.DD(d,5)},
I(d){var x=this
return"RawLinearScale("+B.au(x.c)+"\u2013"+B.au(x.d)+" \u2192 "+B.au(x.a)+"\u2013"+B.au(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.chK,B.W)
x(A.Jc,A.chK)})()
var y={d:B.I("p<mR>")}};
(a=>{a["6fx8/wUEj2nX9+/LJBuYbrjgq9k="]=a.current})($__dart_deferred_initializers__);