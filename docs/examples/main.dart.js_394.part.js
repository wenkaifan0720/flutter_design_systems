((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
biI(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jIO(0,w,i)
if(!(x<1))break;++w}return new A.Jf(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jIO(r,q,i)
if(t===v)break
s=E.aDd(t)
r=C.aDr(Math.floor(r/t)*t,s)
q=C.aDr(Math.ceil(q/t)*t,s)}return new A.Jf(r,q,null,h,d)},
jIO(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d9(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aDr(x*t,Math.max(0,-u))},
cim:function cim(){},
Jf:function Jf(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[248]
A=a.updateHolder(c[246],A)
E=c[273]
C=c[307]
A.cim.prototype={}
A.Jf.prototype={
h0(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
DD(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mP(p,r.h0(0,p),C.cf(p,C.bO(d.gaN()),null,null),E.aDd(p))],y.d)
x=A.jIO(p,q,e)
w=E.aDd(x)
v=D.i.f2(p/x-1e-9)
u=D.i.d9(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aDr(t*x,w)
q.push(new F.mP(s,r.h0(0,s),C.cf(s,C.bO(d.gaN()),w,null),w))}return q},
jo(d){return this.DD(d,5)},
I(d){var x=this
return"RawLinearScale("+B.ax(x.c)+"\u2013"+B.ax(x.d)+" \u2192 "+B.ax(x.a)+"\u2013"+B.ax(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.cim,B.a_)
x(A.Jf,A.cim)})()
var y={d:B.K("p<mP>")}};
(a=>{a["0zre6rUl0/xfXBzdhyUE92dER2s="]=a.current})($__dart_deferred_initializers__);