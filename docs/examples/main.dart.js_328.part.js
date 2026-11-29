((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,E,B={
aXE(d,e,f,g,h,i){var x,w,v,u,t,s,r=Math.min(g,f),q=Math.max(g,f)
if(e){r=Math.min(r,0)
q=Math.max(q,0)}x=r===q
if(x&&e&&r===0){w=Math.max(1,i-1)
for(;;){x=B.icH(0,w,i)
if(!(x<1))break;++w}return new B.De(0,w,null,h,d)}if(x){--r;++q}for(v=null,u=0;u<10;++u,v=t){t=B.icH(r,q,i)
if(t===v)break
s=D.anp(t)
r=A.anz(Math.floor(r/t)*t,s)
q=A.anz(Math.ceil(q/t)*t,s)}return new B.De(r,q,null,h,d)},
icH(d,e,f){var x,w,v=(e-d)/Math.max(1,f),u=C.i.cK(Math.log(v)/2.302585092994046),t=Math.pow(10,u),s=v/t
if(s>=7.071)x=10
else if(s>=3.162)x=5
else{w=s>=1.414?2:1
x=w}return A.anz(x*t,Math.max(0,-u))},
bQp:function bQp(){},
De:function De(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h}},D
A=c[0]
C=c[2]
E=c[214]
B=a.updateHolder(c[210],B)
D=c[242]
B.bQp.prototype={}
B.De.prototype={
jq(d,e){var x,w=this,v=w.d,u=w.c
if(v===u)return(w.a+w.b)/2
x=w.a
return x+(e-u)/(v-u)*(w.b-x)},
Bm(d,e){var x,w,v,u,t,s,r=this,q=r.d,p=r.c
if(q<=p)return A.a([new E.la(p,r.jq(0,p),A.cG(p,A.cd(d.gbf()),null,null),D.anp(p))],y.d)
x=B.icH(p,q,e)
w=D.anp(x)
v=C.i.fm(p/x-1e-9)
u=C.i.cK(q/x+1e-9)
q=A.a([],y.d)
for(t=v;t<=u;++t){s=A.anz(t*x,w)
q.push(new E.la(s,r.jq(0,s),A.cG(s,A.cd(d.gbf()),w,null),w))}return q},
j9(d){return this.Bm(d,5)},
E(d){var x=this
return"RawLinearScale("+A.ap(x.c)+"\u2013"+A.ap(x.d)+" \u2192 "+A.ap(x.a)+"\u2013"+A.ap(x.b)+")"}}
var z=a.updateTypes([]);(function inheritance(){var x=a.inherit
x(B.bQp,A.a_)
x(B.De,B.bQp)})()
var y={d:A.G("o<la>")}};
(a=>{a["9+48abPmcog6cEPashf2PR+9wqA="]=a.current})($__dart_deferred_initializers__);