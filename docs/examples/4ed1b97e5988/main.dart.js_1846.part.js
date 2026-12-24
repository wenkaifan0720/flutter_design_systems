((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
dek(d,e,f,g,h,i,j,k,l){return new A.JD(i,d,h,e,k,f,l,j,g,null)},
Hl:function Hl(d,e,f){this.a=d
this.b=e
this.c=f},
dej:function dej(d,e){this.a=d
this.b=e},
Pd:function Pd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hAv:function hAv(d,e){this.a=d
this.b=e},
JC:function JC(d,e,f){this.a=d
this.b=e
this.d=f},
aKZ:function aKZ(d,e){this.a=d
this.b=e},
Mh:function Mh(d,e,f){this.a=d
this.b=e
this.c=f},
Mi:function Mi(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
JD:function JD(d,e,f,g,h,i,j,k,l,m){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.Q=l
_.a=m},
hAw:function hAw(d,e){this.a=d
this.b=e},
hAx:function hAx(){},
hAy:function hAy(d,e){this.a=d
this.b=e},
hAz:function hAz(d,e){this.a=d
this.b=e},
hAA:function hAA(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hAB:function hAB(d,e){this.a=d
this.b=e},
hAC:function hAC(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[391]
A=a.updateHolder(c[166],A)
D=c[1425]
F=c[365]
G=c[394]
H=c[388]
A.Hl.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.Hl&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.dej.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.Pd.prototype={
amB(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.eew
x=B.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b5y
s=t&&e<=2*v+2*w+3
r=C.eK(e+2,s,!1,y.e)
q=new A.hAv(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.FZ?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.Hl(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.Hl(u,u,!1):new A.Hl(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof A.Pd)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.I(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
A.JC.prototype={}
A.aKZ.prototype={
a9(){return"RawPageStep."+this.b}}
A.Mh.prototype={}
A.Mi.prototype={}
A.JD.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hAw(m,k),h=m.c,g=m.x.amB(h,m.d),f=y.u,e=C.a([],f)
for(x=J.S(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.bZ(new C.a_(!0,u.$2(d,new A.JC(s,!1,C.ap(t))),l),new E.ay("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hAx():new A.hAy(j,s)
e.push(new F.dZ(new A.hAz(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.ag,r,l,!1,l,!0,!0,!0,new E.ay("page "+p,w)))}}h=new A.hAA(m,k,!0,j)
x=h.$1(D.Qi)
h=h.$1(D.aja)
n=m.w.$2(d,new A.Mi(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.E(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.fdd,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aKZ)"])
A.hAv.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:362}
A.hAw.prototype={
$1(d){return this.b.ih(d+1,this.a.d)},
$S:22}
A.hAx.prototype={
$0(){},
$S:0}
A.hAy.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hAz.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.JC(x,x.a===w.c,e))},
$S:13}
A.hAA.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.Qi,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdJ():t.gdm()
t=x.c&&r?new A.hAB(x.d,s):w
return F.bz(w,!1,new A.hAC(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ay(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.ag,!1,w,u,w,w,w,w)},
$S:z+0}
A.hAB.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hAC.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.Mh(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.Hl,A.Pd,A.JC,A.Mh,A.Mi])
x(C.fW,[A.dej,A.aKZ])
w(A.hAv,C.dU)
w(A.JD,C.i)
x(C.d6,[A.hAw,A.hAz,A.hAA,A.hAC])
x(C.dY,[A.hAx,A.hAy,A.hAB])})()
C.cv(b.typeUniverse,JSON.parse('{"JD":{"i":[],"b":[]}}'))
var y={l:C.M("o<Hl>"),u:C.M("o<b>"),g:C.M("ay<aKZ>"),q:C.M("ay<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.FZ=new A.dej(2,"stable")
D.a36=new A.Pd(1,1,D.FZ,null)
D.eew=x([],y.l)
D.Qi=new A.aKZ(0,"previous")
D.aja=new A.aKZ(1,"next")
D.b5y=new A.dej(0,"compact")})()};
(a=>{a["G/s3TfWjxgSl+bXshB9efbdQmOg="]=a.current})($__dart_deferred_initializers__);