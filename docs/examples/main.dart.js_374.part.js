((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,D,F,A={
beM(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=A.jkg(0,w,i)
if(!(x<1))break;++w}return new A.Iq(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=A.jkg(r,q,i)
if(t===v)break
s=E.aA6(t)
r=C.aAi(Math.floor(r/t)*t,s)
q=C.aAi(Math.ceil(q/t)*t,s)}return new A.Iq(r,q,null,h,d)},
jkg(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=D.i.d_(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return C.aAi(x*t,Math.max(0,-u))},
ccd:function ccd(){},
Iq:function Iq(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},E,C
B=c[0]
D=c[2]
F=c[244]
A=a.updateHolder(c[243],A)
E=c[266]
C=c[302]
A.ccd.prototype={}
A.Iq.prototype={
hl(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
Dm(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return B.a([new F.mD(p,r.hl(0,p),C.cr(p,C.bR(d.gaO()),null,null),E.aA6(p))],y.d)
x=A.jkg(p,q,e)
w=E.aA6(x)
v=D.i.eU(p/x-1e-9)
u=D.i.d_(q/x+1e-9)
q=B.a([],y.d)
for(t=v;t<=u;++t){s=C.aAi(t*x,w)
q.push(new F.mD(s,r.hl(0,s),C.cr(s,C.bR(d.gaO()),w,null),w))}return q},
jz(d){return this.Dm(d,5)},
G(d){var x=this
return"RawLinearScale("+B.at(x.c)+"\u2013"+B.at(x.d)+" \u2192 "+B.at(x.a)+"\u2013"+B.at(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(A.ccd,B.U)
x(A.Iq,A.ccd)})()
var y={d:B.H("o<mD>")}};
(a=>{a["myEnQFq3ILmCvKyKq+9lcNX9s9k="]=a.current})($__dart_deferred_initializers__);