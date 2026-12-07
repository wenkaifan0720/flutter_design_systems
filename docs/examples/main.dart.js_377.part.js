((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
bi8(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jCs(0,w,i)
if(!(x<1))break;++w}return new A.J3(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jCs(r,q,i)
if(t===v)break
s=E.aCK(t)
r=C.aCV(Math.floor(r/t)*t,s)
q=C.aCV(Math.ceil(q/t)*t,s)}return new A.J3(r,q,null,h,d)},
jCs(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d8(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aCV(x*t,Math.max(0,-u))},
cgN:function cgN(){},
J3:function J3(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[246]
A=a.updateHolder(c[244],A)
E=c[267]
C=c[302]
A.cgN.prototype={}
A.J3.prototype={
h3(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
Dy(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mO(p,r.h3(0,p),C.ck(p,C.bO(d.gaP()),null,null),E.aCK(p))],y.d)
x=A.jCs(p,q,e)
w=E.aCK(x)
v=D.i.f0(p/x-1e-9)
u=D.i.d8(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aCV(t*x,w)
q.push(new F.mO(s,r.h3(0,s),C.ck(s,C.bO(d.gaP()),w,null),w))}return q},
jr(d){return this.Dy(d,5)},
I(d){var x=this
return"RawLinearScale("+B.ax(x.c)+"\u2013"+B.ax(x.d)+" \u2192 "+B.ax(x.a)+"\u2013"+B.ax(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.cgN,B.Z)
x(A.J3,A.cgN)})()
var y={d:B.I("p<mO>")}};
(a=>{a["Rtw7+51Z9ESuNi1A+CheuMx6mqo="]=a.current})($__dart_deferred_initializers__);