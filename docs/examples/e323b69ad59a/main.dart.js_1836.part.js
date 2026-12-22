((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,C,B,E,A={
dbX(d,e,f,g,h,i,j,k,l){return new A.Jk(i,d,h,e,k,f,l,j,g,null)},
H5:function H5(d,e,f){this.a=d
this.b=e
this.c=f},
dbW:function dbW(d,e){this.a=d
this.b=e},
OG:function OG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.e=g},
hwJ:function hwJ(d,e){this.a=d
this.b=e},
Jj:function Jj(d,e,f){this.a=d
this.b=e
this.d=f},
aJx:function aJx(d,e){this.a=d
this.b=e},
LS:function LS(d,e,f){this.a=d
this.b=e
this.c=f},
LT:function LT(d,e,f,g){var _=this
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
hwK:function hwK(d,e){this.a=d
this.b=e},
hwL:function hwL(){},
hwM:function hwM(d,e){this.a=d
this.b=e},
hwN:function hwN(d,e){this.a=d
this.b=e},
hwO:function hwO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hwP:function hwP(d,e){this.a=d
this.b=e},
hwQ:function hwQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g}},D,F,G,H
J=c[1]
C=c[0]
B=c[2]
E=c[384]
A=a.updateHolder(c[165],A)
D=c[1409]
F=c[358]
G=c[387]
H=c[381]
A.H5.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.H5&&e.a===this.a&&e.b===this.b&&e.c===this.c},
ga8(d){return C.aM(this.a,this.b,this.c,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){var x=""+this.a
return this.c?"gap "+x+"-"+this.b:"page "+x}}
A.dbW.prototype={
a9(){return"RawPageWindowShape."+this.b}}
A.OG.prototype={
alo(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i.$2(d,e)
if(e<=0)return D.ecX
x=B.p.E(d,0,e-1)+1
w=j.a
v=j.b
u=j.c
t=u!==D.b4C
s=t&&e<=2*v+2*w+3
r=C.eJ(e+2,s,!1,y.e)
q=new A.hwJ(e,r)
if(!s){q.$2(1,v)
p=e-v
q.$2(p+1,e)
q.$2(x-w,x+w)
if(t){t=2*w
o=u===D.Fs?t+2:t+1
if(x<=v+w+1)q.$2(v+1,v+o)
if(x>=p-w)q.$2(p-o+1,p)}}n=C.a([],y.l)
for(m=1;m<=e;){if(r[m]){u=m-1
n.push(new A.H5(u,u,!1));++m
continue}l=m
for(;;){if(!(l<e&&!r[l+1]))break;++l}u=m-1
n.push(l===m?new A.H5(u,u,!1):new A.H5(u,l-1,!0))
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
A.aJx.prototype={
a9(){return"RawPageStep."+this.b}}
A.LS.prototype={}
A.LT.prototype={}
A.Jk.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=F.W(d),j=m.e,i=new A.hwK(m,k),h=m.c,g=m.x.alo(h,m.d),f=y.u,e=C.a([],f)
for(x=J.S(g),w=y.q,v=m.Q,u=m.f,t=y.k;x.B();){s=x.gF()
r=s.c
q=s.a
p=""+q
if(r)e.push(new E.bZ(new C.a_(!0,u.$2(d,new A.Jj(s,!1,C.am(t))),l),new E.ax("gap "+p,w)))
else{r=q===h
q=i.$1(q)
o=r?new A.hwL():new A.hwM(j,s)
e.push(new F.dW(new A.hwN(m,s),l,o,l,l,r,!1,l,l,!1,v,B.r,l,l,l,l,q,l,l,G.af,r,l,!1,l,!0,!0,!0,new E.ax("page "+p,w)))}}h=new A.hwO(m,k,!0,j)
x=h.$1(D.PJ)
h=h.$1(D.ait)
n=m.w.$2(d,new A.LT(e,g,x,h))
if(n==null){f=C.a([],f)
if(x!=null)f.push(x)
B.d.D(f,e)
if(h!=null)f.push(h)
n=H.D(f,B.i,l,B.b,B.f,0,l,l)}h=m.y
if(h==null)return n
return C.J(l,l,l,n,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,h,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,B.faR,l,l,l,l,l,l,l,l,l,l,B.n,l)}}
var z=a.updateTypes(["b?(aJx)"])
A.hwJ.prototype={
$2(d,e){var x,w,v
for(x=Math.max(d,1),w=Math.min(e,this.a),v=this.b;x<=w;++x)v[x]=!0},
$S:323}
A.hwK.prototype={
$1(d){return this.b.ic(d+1,this.a.d)},
$S:21}
A.hwL.prototype={
$0(){},
$S:0}
A.hwM.prototype={
$0(){return this.a.$1(this.b.a)},
$S:0}
A.hwN.prototype={
$3(d,e,f){var x=this.b,w=this.a
return w.f.$2(d,new A.Jj(x,x.a===w.c,e))},
$S:13}
A.hwO.prototype={
$1(d){var x=this,w=null,v=x.a,u=d===D.PJ,t=v.c,s=u?t-1:t+1,r=s>=0&&s<v.d
t=x.b
u=u?t.gdG():t.gdi()
t=x.c&&r?new A.hwP(x.d,s):w
return F.by(w,!1,new A.hwQ(v.r,d,r,s),w,w,!0,w,!0,w,w,!1,new E.ax(d,y.g),!0,B.r,!1,v.Q,w,w,t,w,G.af,!1,w,u,w,w,w,w)},
$S:z+0}
A.hwP.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.hwQ.prototype={
$3(d,e,f){var x=this,w=x.c?x.d:null
return x.a.$2(d,new A.LS(x.b,w,e))},
$S:13};(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a8,[A.H5,A.OG,A.Jj,A.LS,A.LT])
x(C.h1,[A.dbW,A.aJx])
w(A.hwJ,C.dY)
w(A.Jk,C.i)
x(C.d6,[A.hwK,A.hwN,A.hwO,A.hwQ])
x(C.dX,[A.hwL,A.hwM,A.hwP])})()
C.cA(b.typeUniverse,JSON.parse('{"Jk":{"i":[],"b":[]}}'))
var y={l:C.M("o<H5>"),u:C.M("o<b>"),g:C.M("ax<aJx>"),q:C.M("ax<m>"),k:C.M("a0"),e:C.M("z")};(function constants(){var x=a.makeConstList
D.Fs=new A.dbW(2,"stable")
D.a2r=new A.OG(1,1,D.Fs,null)
D.ecX=x([],y.l)
D.PJ=new A.aJx(0,"previous")
D.ait=new A.aJx(1,"next")
D.b4C=new A.dbW(0,"compact")})()};
(a=>{a["jbAIM3Czk7EgeYgjhGro3OiU1LU="]=a.current})($__dart_deferred_initializers__);