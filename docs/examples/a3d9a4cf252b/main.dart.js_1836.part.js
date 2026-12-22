((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
dbS(d,e,f,g,h,i,j,k,l){return new A.Jk(i,d,h,e,k,f,l,j,g,null)},
H6:function H6(d,e,f){this.a=d
this.b=e
this.c=f},
dbR:function dbR(d,e){this.a=d
this.b=e},
OG:function OG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hww:function hww(d,e){this.a=d
this.b=e},
Jj:function Jj(d,e,f){this.a=d
this.b=e
this.d=f},
aJv:function aJv(d,e){this.a=d
this.b=e},
LR:function LR(d,e,f){this.a=d
this.b=e
this.c=f},
LS:function LS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
Jk:function Jk(d,e,f,g,h,i,j,k,l,m){var _=this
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
hwx:function hwx(d,e){this.a=d
this.b=e},
hwy:function hwy(){},
hwz:function hwz(d,e){this.a=d
this.b=e},
hwA:function hwA(d,e){this.a=d
this.b=e},
hwB:function hwB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hwC:function hwC(d,e){this.a=d
this.b=e},
hwD:function hwD(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[384]
A=a.updateHolder(c[165],A)
D=c[1408]
F=c[358]
G=c[387]
H=c[381]
A.H6.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.H6&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.dbR.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.OG.prototype={
alo(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.ecW
x=B.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b4B
s=t&&e<=2*v+2*w+3
r=C.eJ(e+2,s,!1,y.e)
q=new A.hww(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.Fs?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.H6(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.H6(u,u,!1):new A.H6(u,l-1,!0))
k=l+1
m=k}return n},
j(d,e){var x,w=this
if(e==null)return!1
x=!1
if(e instanceof A.OG)if(e.a===w.a)if(e.b===w.b)if(e.c===w.c)x=J.H(e.e,w.e)
return x},
ga8(d){var x=this
return C.aM(x.a,x.b,x.c,!0,x.e,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=this
return x.e!=null?"RawPageWindow.from(\u2026)":"RawPageWindow(siblings: "+x.a+", boundaries: "+x.b+", shape: "+x.c.b+", fillSingleGaps: true)"}}
A.Jj.prototype={}
A.aJv.prototype={
a9(){return"RawPageStep."+this.b}}
A.LR.prototype={}
A.LS.prototype={}
A.Jk.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hwx(m,k),h=m.c,g=m.x.alo(h,m.d),f=y.u,e=C.a([],f)
for(x=J.S(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.bZ(new C.a_(!0,u.$2(d,new A.Jj(s,!1,C.am(t))),l),new E.ax("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hwy():new A.hwz(j,s)
e.push(new F.dW(new A.hwA(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.ae,r,l,!1,l,!0,!0,!0,new E.ax("page "+p,w)))}}h=new A.hwB(m,k,!0,j)
x=h.$1(D.PJ)
h=h.$1(D.aiq)
n=m.w.$2(d,new A.LS(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.D(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.faQ,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aJv)"])
A.hww.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:338}
A.hwx.prototype={
$1(d){return this.b.ib(d+1,this.a.d)},
$S:21}
A.hwy.prototype={
$0(){},
$S:0}
A.hwz.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hwA.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.Jj(x,x.a===w.c,e))},
$S:13}
A.hwB.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.PJ,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdG():t.gdh()
t=x.c&&r?new A.hwC(x.d,s):w
return F.by(w,!1,new A.hwD(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ax(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.ae,!1,w,u,w,w,w,w)},
$S:z+0}
A.hwC.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hwD.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.LR(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.H6,A.OG,A.Jj,A.LR,A.LS])
x(C.h1,[A.dbR,A.aJv])
w(A.hww,C.dY)
w(A.Jk,C.i)
x(C.d6,[A.hwx,A.hwA,A.hwB,A.hwD])
x(C.dX,[A.hwy,A.hwz,A.hwC])})()
C.cA(b.typeUniverse,JSON.parse('{"Jk":{"i":[],"b":[]}}'))
var y={l:C.M("o<H6>"),u:C.M("o<b>"),g:C.M("ax<aJv>"),q:C.M("ax<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.Fs=new A.dbR(2,"stable")
D.a2r=new A.OG(1,1,D.Fs,null)
D.ecW=x([],y.l)
D.PJ=new A.aJv(0,"previous")
D.aiq=new A.aJv(1,"next")
D.b4B=new A.dbR(0,"compact")})()};
(a=>{a["99Am6XyKVeEWZwOOP8fFvzDNbfs="]=a.current})($__dart_deferred_initializers__);