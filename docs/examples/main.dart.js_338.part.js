((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,E,B={
b3r(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=B.iO5(0,w,i)
if(!(x<1))break;++w}return new B.Ek(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=B.iO5(r,q,i)
if(t===v)break
s=D.as9(t)
r=A.ask(Math.floor(r/t)*t,s)
q=A.ask(Math.ceil(q/t)*t,s)}return new B.Ek(r,q,null,h,d)},
iO5(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=C.i.cL(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return A.ask(x*t,Math.max(0,-u))},
bZU:function bZU(){},
Ek:function Ek(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},D
A=c[0]
C=c[2]
E=c[230]
B=a.updateHolder(c[226],B)
D=c[251]
B.bZU.prototype={}
B.Ek.prototype={
hN(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
BL(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return A.a([new E.lt(p,r.hN(0,p),A.cm(p,A.c_(d.gaT()),null,null),D.as9(p))],y.d)
x=B.iO5(p,q,e)
w=D.as9(x)
v=C.i.fe(p/x-1e-9)
u=C.i.cL(q/x+1e-9)
q=A.a([],y.d)
for(t=v;t<=u;++t){s=A.ask(t*x,w)
q.push(new E.lt(s,r.hN(0,s),A.cm(s,A.c_(d.gaT()),w,null),w))}return q},
iU(d){return this.BL(d,5)},
D(d){var x=this
return"RawLinearScale("+A.at(x.c)+"\u2013"+A.at(x.d)+" \u2192 "+A.at(x.a)+"\u2013"+A.at(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(B.bZU,A.a0)
x(B.Ek,B.bZU)})()
var y={d:A.G("p<lt>")}};
(a=>{a["cMWWCNlZCdj0LxrDZFqE8QRD/QY="]=a.current})($__dart_deferred_initializers__);