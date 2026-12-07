((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,L,M,H,I,A={
lFz(d){var x,w,v,u,t,s,r
for(x=d.length,w=1/0,v=0;v<x;++v)for(u=d[v].b,t=u.length,s=1;s<t;++s){r=Math.abs(u[s].a-u[s-1].a)
if(r>0)w=Math.min(w,r)}return w},
lFA(d,e,f,g,h,i){var x,w,v,u,t=null
if(h!=null)return h.$1(d)
switch(f.a){case 0:return E.ck(d,E.bO(e.gaP()),t,t)
case 2:x=C.i.am(d)
return g!=null&&x>=0&&x<g.length?g[x]:E.ck(x+1,E.bO(e.gaP()),t,t)
case 1:w=new B.bI(B.Lp(C.i.am(d),0,!1),0,!1)
if(i==1/0||i==-1/0)return e.iY(w)
if(i>=31536e6){v=e.gaP()
u=e.gaP()
return E.lA(v.id,w,e.gbg(),u,e.gbh())}if(i>=24192e5)return e.mW(w)
if(i>=864e5)return e.iY(w)
v=e.gaP()
u=e.gaP()
return E.lA(v.fy,w,e.gbg(),u,e.gbh())+e.grA()+e.b1P(new H.fx(B.fC(w),B.jZ(w),B.Sk(w)))}},
Ax(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t){return new A.amn(o,d,m,r,e,l,s,p,g,h,q,t,n,j,k,f,i,null)},
kNN(d){var x=d.r
x=x==null?null:x.length
return x==null?C.e.b2(d.c,0,new A.hRL()):x},
kNO(d){var x,w,v,u,t,s,r,q,p,o,n,m,l
for(x=d.c,w=x.length,v=1/0,u=-1/0,t=1/0,s=-1/0,r=0;r<w;++r)for(q=x[r].b,p=q.length,o=0;o<p;++o){n=q[o]
m=n.a
v=Math.min(v,m)
u=Math.max(u,m)
l=n.b
if(l==null)continue
t=Math.min(t,l)
s=Math.max(s,l)}if(d.f===D.o6){u=Math.max(0,A.kNN(d)-1)
v=0}if(v>u){v=0
u=1}if(t>s){t=0
s=1}l=F.bi8(1,d.x,s,t,0,d.y)
return new A.cI8(v,u,l.c,l.d)},
hB:function hB(d,e){this.a=d
this.b=e},
hl:function hl(d,e){this.a=d
this.b=e},
cgp:function cgp(d,e){this.a=d
this.b=e},
MB:function MB(d,e){this.a=d
this.b=e},
iC:function iC(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o},
amn:function amn(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.z=l
_.Q=m
_.as=n
_.at=o
_.ax=p
_.ay=q
_.ch=r
_.CW=s
_.cy=t
_.a=u},
cI8:function cI8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aWR:function aWR(){},
hJp:function hJp(){},
hJB:function hJB(d){this.a=d},
hJA:function hJA(d){this.a=d},
hJz:function hJz(d){this.a=d},
hJw:function hJw(d){this.a=d},
hJr:function hJr(d){this.a=d},
hJy:function hJy(d,e){this.a=d
this.b=e},
hJx:function hJx(d){this.a=d},
hJq:function hJq(d){this.a=d},
hJv:function hJv(d,e){this.a=d
this.b=e},
hJt:function hJt(d,e){this.a=d
this.b=e},
hJu:function hJu(d,e){this.a=d
this.b=e},
hJs:function hJs(d){this.a=d},
bBI:function bBI(d,e,f,g,h,i,j,k){var _=this
_.d=$
_.e=d
_.w=_.r=_.f=null
_.WZ$=e
_.X_$=f
_.AG$=g
_.a7T$=h
_.xx$=i
_.cf$=j
_.ao$=k
_.c=_.a=null},
hRO:function hRO(d){this.a=d},
hRN:function hRN(){},
hRL:function hRL(){},
hRP:function hRP(d,e,f){this.a=d
this.b=e
this.c=f},
hRM:function hRM(){},
hRT:function hRT(d){this.a=d},
hRQ:function hRQ(d,e){this.a=d
this.b=e},
hRR:function hRR(d,e){this.a=d
this.b=e},
hRS:function hRS(d,e){this.a=d
this.b=e},
bOy:function bOy(){},
dsX:function dsX(){},
kQu(d,e){var x
switch(d.a){case 0:x=1000
break
case 1:x=6e4
break
case 2:x=36e5
break
case 3:x=864e5
break
case 4:x=6048e5
break
case 5:x=2629746e3
break
case 6:x=31556952e3
break
default:x=null}return e*x},
liz(d,e,f){var x,w
A:{if(D.IZ===f){x=d.cdM(new H.fx(B.fC(e),B.jZ(e),B.Sk(e)),!0)
break A}if(D.J_===f||D.J0===f){x=d.b1P(new H.fx(B.fC(e),B.jZ(e),B.Sk(e)))
break A}if(D.a9u===f||D.aUU===f){x=d.gaP()
w=d.gaP()
w=E.lA(x.fy,e,d.gbg(),w,d.gbh())
x=w
break A}if(D.Wk===f){if(B.ag(e)===1){x=d.gaP()
w=d.gaP()
w=E.lA(x.id,e,d.gbg(),w,d.gbh())
x=w}else{x=d.gaP()
w=d.gaP()
w=E.lA(x.go,e,d.gbg(),w,d.gbh())
x=w}break A}if(D.Wl===f){x=d.gaP()
w=d.gaP()
w=E.lA(x.id,e,d.gbg(),w,d.gbh())
x=w
break A}x=null}return x},
liA(d,e,f){var x,w,v,u,t=(e.a-d.a)/Math.max(1,f)
for(x=0;x<19;++x){w=D.doW[x]
v=w.a
u=w.b
if(A.kQu(v,u)>=t)return new B.B(v,u)}return new B.B(D.Wl,Math.max(1,C.i.am(F.jCs(0,t/A.kQu(D.Wl,1),1))))},
liy(d,e,f){var x
switch(e.a){case 0:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d),B.jZ(d),B.Sk(d)-C.q.ab(B.Sk(d),f),0)
break
case 1:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d),B.jZ(d)-C.q.ab(B.jZ(d),f),0,0)
break
case 2:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d)-C.q.ab(B.fC(d),f),0,0,0)
break
case 3:x=B.W(B.aa(d),B.ag(d),B.aC(d)-C.q.ab(B.aC(d)-1,f),0,0,0,0)
break
case 4:x=B.W(B.aa(d),B.ag(d),B.aC(d)-(B.b7(d)-1),0,0,0,0)
break
case 5:x=B.W(B.aa(d),B.ag(d)-C.q.ab(B.ag(d)-1,f),1,0,0,0,0)
break
case 6:x=B.W(B.aa(d)-C.q.ab(B.aa(d),f),1,1,0,0,0,0)
break
default:x=null}return x},
kIv(d,e,f){var x
switch(e.a){case 0:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d),B.jZ(d),B.Sk(d)+f,0)
break
case 1:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d),B.jZ(d)+f,0,0)
break
case 2:x=B.W(B.aa(d),B.ag(d),B.aC(d),B.fC(d)+f,0,0,0)
break
case 3:x=B.W(B.aa(d),B.ag(d),B.aC(d)+f,0,0,0,0)
break
case 4:x=B.W(B.aa(d),B.ag(d),B.aC(d)+7*f,0,0,0,0)
break
case 5:x=B.W(B.aa(d),B.ag(d)+f,1,0,0,0,0)
break
case 6:x=B.W(B.aa(d)+f,1,1,0,0,0,0)
break
default:x=null}return x},
Pd:function Pd(d,e){this.a=d
this.b=e},
eHt:function eHt(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h},
IZ:function IZ(d,e,f,g){var _=this
_.c=d
_.f=e
_.a=f
_.b=g}},D,F,E,K,G
J=c[1]
B=c[0]
C=c[2]
L=c[315]
M=c[557]
H=c[243]
I=c[246]
A=a.updateHolder(c[193],A)
D=c[501]
F=c[244]
E=c[302]
K=c[313]
G=c[321]
A.hB.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hB&&e.a===this.a&&e.b==this.b},
ga2(d){return B.aE(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){return"RawChartPoint("+B.ax(this.a)+", "+B.ax(this.b)+")"}}
A.hl.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hl&&e.a===this.a&&B.bK(e.b,this.b)},
ga2(d){return B.aE(this.a,B.cC(this.b),C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){return"RawChartSeries("+this.a+", "+this.b.length+" points)"}}
A.cgp.prototype={
a7(){return"RawChartXAxis."+this.b}}
A.MB.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.MB&&e.a===this.a&&e.b===this.b},
ga2(d){return B.aE(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){return"RawChartPointRef("+this.a+", "+this.b+")"}}
A.iC.prototype={
av9(d){var x=this.w[d.a].b[d.b],w=this.d.h3(0,x.a),v=this.e,u=x.b
return new B.t(w,v.h3(0,u==null?v.c:u))}}
A.amn.prototype={
p(){var x=null
return new A.bBI(D.az5,x,!1,!1,!1,x,x,x)},
dt(d,e){return this.d.$2(d,e)}}
A.cI8.prototype={}
A.aWR.prototype={
sQU(d){var x,w,v=d==null
if(this.xx$==null!==v){x=$.aw
w=this.gbtA()
if(v)x.an$.d.a.e.az(0,w)
else x.an$.d.a.e.D(0,w)}this.xx$=d},
btB(d){var x,w,v,u,t,s=this,r=null
if(!(d instanceof B.dO)||!d.b.i(0,C.hg)||s.xx$==null||s.c==null)return C.ao
x=s.c
x.toString
w=B.iv(x,r,y.X)
x=y.F
v=y.g
while(w!=null){if(!w.gk0())return C.ao
u=w.b
if(u==null)w=r
else{t=u.c
t.toString
t=B.a_(t,r,v)
w=x.a(t==null?r:t.Q)}}s.NW()
return C.b_},
gHr(){var x=this.gabu()
if(x==null){x=this.WZ$
if(x==null){x=B.bT(!0,null,!0,!0,null,null,!1)
this.WZ$=x}}return x},
b6w(d){var x,w=this
if(d==w.gabu())return
x=d==null?w.WZ$:d
if(x!=null)x.a1(w.gRk())
w.gHr().ap(w.gRk())},
b0U(){var x,w=this
w.sQU(null)
w.gHr().a1(w.gRk())
x=w.WZ$
if(x!=null)x.m()},
bot(){var x=this
if(x.c==null)return
if(!x.gHr().gbw()&&x.gasZ()&&x.xx$==null)x.NW()
else x.n(new A.hJp())},
gb4U(){var x=B.ah(y.C)
if(this.gHr().gbw())x.D(0,C.u)
if(this.X_$)x.D(0,C.X)
return x},
b4T(d,e,f,g,h,i,j,k,l,m,n){var x,w,v=this,u=null,t=v.c
t.toString
t=B.N(t,G.C,y.r)
if(t==null)t=G.B
x=new A.hJB(v)
t=k==null?u:B.bU([new B.ou(t.ga6q(),u,u),k],y.D,y.M)
w=v.gHr()
return B.G(u,u,u,B.dF(!1,u,K.En(B.c9(B.cT(C.aB,new B.a2(!0,e,u),C.r,!0,u,u,x,u,new A.hJs(x),new A.hJt(v,l),new A.hJu(v,l),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,new A.hJv(v,l),u,u,u,u,u,u,u,u),C.al,u,u,new A.hJw(v),new A.hJx(v),new A.hJy(v,l),!0),!1,u,!0,u,u,u,new A.hJz(v),u,u),u,u,u,w,!0,u,u,u,new A.hJA(h),u,u),!0,u,u,t,m,u,!1,u,!1,u,u,u,u,u,u,u,u,g,u,u,u,f,u,u,u,u,u,u,u,u,u,u,u,u,j,u,u,u,u,u,i,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.m,n)}}
A.bBI.prototype={
gI3(){var x,w=this,v=w.d
if(v===$){x=B.h1(null,1,w)
x.eA()
x.f2$.D(0,new A.hRO(w))
w.d!==$&&B.aI()
w.d=x
v=x}return v},
gabu(){return this.a.CW},
gasZ(){return this.r!=null},
NW(){return this.It(null,null)},
aE(){this.aL()
this.gHr().ap(this.gRk())},
aq(d){var x,w,v,u,t,s=this
s.au(d)
s.b6w(d.CW)
if(B.bK(d.c,s.a.c)){x=s.a
x=d.f===x.f&&d.x===x.x&&d.y===x.y}else x=!1
if(x)return
x=s.gI3()
w=x.x
w===$&&B.m()
s.e=s.RX(w,d)
s.f=s.aFG(w,d)
x.su(0)
w=s.c
w.toString
w=E.bM(w)
v=s.a.cy
if(v==null)v=new E.bX(1,400)
E.fg(x,1,new E.k8(w).yb(v),M.bd,null)
u=s.r
if(u!=null){x=u.a
w=!1
if(x>=0){v=s.a.c
if(x<v.length){t=u.b
if(t>=0){x=v[x].b
x=t<x.length&&x[t].b!=null}else x=w}else x=w}else x=w
x=!x}else x=!1
if(x){s.r=null
s.sQU(null)
s.AG$=!1
s.a.toString}},
m(){this.gI3().m()
this.b0U()
this.bgQ()},
aFG(d,e){var x,w,v,u,t=A.kNO(e),s=this.f
if(s==null||d>=1)return t
x=B.b5(s.a,t.a,d)
x.toString
w=B.b5(s.b,t.b,d)
w.toString
v=B.b5(s.c,t.c,d)
v.toString
u=B.b5(s.d,t.d,d)
u.toString
return new A.cI8(x,w,v,u)},
RX(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k
if(d>=1||this.e.length===0)return e.c
x=A.kNO(e)
w=C.q.K(0,x.c,x.d)
v=B.a([],y.c)
for(u=e.c,t=y.e,s=0;s<u.length;++s){r=u[s]
q=B.a([],t)
for(p=0;o=u[s].b,p<o.length;++p){n=this.e
m=s<n.length&&p<n[s].b.length?n[s].b[p]:null
l=o[p]
o=l.b
if(o==null)o=l
else{n=m==null
k=n?null:m.a
if(k==null)k=l.a
k=B.b5(k,l.a,d)
k.toString
n=n?null:m.b
o=new A.hB(k,B.b5(n==null?w:n,o,d))}q.push(o)}v.push(new A.hl(r.a,q))}return v},
ap8(d,e){var x=this.a
return A.lFA(d,e,x.f,x.r,x.z,A.lFz(x.c))},
ap9(d,e){var x=null,w=this.a.Q
w=w==null?x:w.$1(d)
if(w==null){w=this.a.as
w=w==null?x:w.qJ(d,e)}return w==null?E.ck(d,E.bO(e.gaP()),x,x):w},
a3a(d,e){var x=this.a.c[d.a],w=x.b[d.b],v=this.ap8(w.a,e),u=w.b
u.toString
return e.a6p(v,x.a,this.ap9(u,e))},
anm(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=l.a,j=k.ax
if(j!=null)return j
x=B.ah(y.i)
for(k=k.c,w=k.length,v=1/0,u=-1/0,t=0;t<k.length;k.length===w||(0,B.K)(k),++t)for(s=k[t].b,r=s.length,q=0;q<s.length;s.length===r||(0,B.K)(s),++q){p=s[q]
o=p.b
if(o==null)continue
x.D(0,p.a)
v=Math.min(v,o)
u=Math.max(u,o)}k=y.s
n=B.a([d.aq3(l.a.c.length)],k)
if(x.a!==0){m=B.aP(x,x.$ti.c)
C.e.mu(m)
C.e.E(n,B.a([d.aq2(m.length),d.Fi(l.ap8(C.e.gaj(m),d),l.ap8(C.e.gb9(m),d)),d.VD(l.ap9(v,d),l.ap9(u,d))],k))}return C.e.aT(n,d.grA())},
Cb(d,e,f){var x,w=this,v=d==null
if(v)w.AG$=!1
x=J.y(d,w.r)
if(x&&e==w.xx$)return
w.n(new A.hRP(w,d,e))
if(x)return
w.a.toString
if(f&&!v){v=w.c
v.toString
x=B.N(v,G.C,y.r)
E.CR(v,w.a3a(d,x==null?G.B:x))}},
It(d,e){return this.Cb(d,e,!1)},
bL5(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=this.w
if(g==null)return h
x=g.d
w=x instanceof A.IZ
v=w?x.cfH(d.a):h
if(w&&v==null)return h
for(w=d.a,u=g.e,t=d.b,s=g.w,r=h,q=1/0,p=1/0,o=0;o<this.a.c.length;++o){n=s[o].b
for(m=0;m<n.length;++m){l=n[m]
k=l.b
if(k==null)continue
if(v!=null&&C.i.am(l.a)!==v)continue
j=Math.abs(x.h3(0,l.a)-w)
i=Math.abs(u.h3(0,k)-t)
if(!(j<q-0.5))l=j<=q+0.5&&i<p
else l=!0
if(l){r=new A.MB(o,m)
q=Math.min(j,q)
p=i}}}return r},
a_s(d,e){var x=d.a,w=this.a.c[x].b,v=d.b+e,u=w.length
for(;;){if(!(v>=0&&v<u))break
if(w[v].b!=null)return new A.MB(x,v)
v+=e}return null},
ae3(d,e){var x,w,v,u,t
for(x=d;w=this.a.c,x<w.length;++x){v=w[x].b.length
w=e?v:-1
u=e?-1:1
t=this.a_s(new A.MB(x,w),u)
if(t!=null)return t}return null},
aTD(d){var x,w,v,u,t=this,s=t.r,r=s==null,q=r?null:t.a_s(s,d)
if(q!=null)return q
if(r)x=d>0?-1:t.a.c.length
else x=s.a
w=x+d
r=d>0
for(;;){if(!(w>=0&&w<t.a.c.length))break
v=t.a.c[w].b.length
u=t.a_s(new A.MB(w,r?-1:v),d)
if(u!=null)return u
w+=d}return null},
bjc(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this.a.c,i=d.a,h=j[i].b[d.b],g=h.b
g.toString
for(x=j.length,w=e>0,v=h.a,u=null,t=null,s=0;s<x;++s){if(s===i)continue
r=j[s].b
for(q=r.length,p=s<i,o=s>i,n=0;n<q;++n){m=r[n]
l=m.b
if(l==null||m.a!==v)continue
k=!0
if(w){if(!(l>g)){m=l===g&&o
k=m}}else if(!(l<g)){m=l===g&&p
k=m}if(k)if(t!=null)m=w?l<t:l>t
else m=!0
else m=!1
if(m){u=new A.MB(s,n)
t=l}}}return u},
ajo(d){var x,w,v=this,u=null,t=v.c.q(y.I).w,s=v.r
if(d.i(0,C.hg)){if(s==null)return C.ao
v.It(u,u)
return C.b_}else if(d.i(0,C.cj)||d.i(0,C.cu)){x=d.i(0,C.cj)!==(t===C.I)?1:-1
if(s==null)w=v.ae3(0,x<0)
else{t=v.a_s(s,x)
w=t==null?s:t}}else if(d.i(0,C.c0)||d.i(0,C.by)){x=d.i(0,C.c0)?1:-1
if(s==null)w=v.ae3(0,!1)
else{t=v.bjc(s,x)
w=t==null?s:t}}else if(d.i(0,C.d9)||d.i(0,C.df)){t=s==null?u:s.a
if(t==null)t=0
w=v.ae3(t,d.i(0,C.df))}else return C.ao
if(w!=null)v.Cb(w,u,!0)
return C.b_},
bov(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=null,a1=d.gI3().x
a1===$&&B.m()
x=d.a
x.toString
w=d.aFG(a1,x)
v=d.c.q(y.I).w
u=v===C.I
t=d.a.w.Y(v).oz(new B.F(0,0,0+a2.a,0+a2.b))
x=t.d
s=t.b
r=new F.J3(w.c,w.d,a0,x,s)
q=new A.hRM()
p=r.Dy(a3,d.a.y)
o=d.a
n=o.Q
if(n!=null)m=q.$2(p,n)
else{o=o.as
o=o==null?a0:o.atQ(p,a3)
m=o==null?p:o}o=t.c
n=t.a
l=d.a.at
l=l==null?a0:l.$1(m)
k=Math.min(o-n,Math.max(0,B.eL(l==null?0:l)))
if(k>0)t=u?new B.F(n,s,o-k,x):new B.F(n+k,s,o,x)
j=u?t.c:t.a
i=u?t.a:t.c
x=d.a
switch(x.f.a){case 0:s=new F.J3(w.a,w.b,a0,j,i)
h=s
s=x
x=h
break
case 1:s=B.Lp(C.i.am(w.a),0,!1)
o=B.Lp(C.i.am(w.b),0,!1)
o=new A.eHt(new B.bI(s,0,!1),new B.bI(o,0,!1),new F.J3(s,o,a0,j,i),j,i)
s=x
x=o
break
case 2:x=A.kNN(x)
s=d.a
x=new A.IZ(x,s.r,j,i)
break
default:s=x
x=a0}g=d.RX(a1,s)
f=d.r
e=f==null?a0:g[f.a].b[f.b]
a1=q.$2(x.Dy(a3,d.a.y),d.a.z)
if(e==null)s=a0
else{s=x.h3(0,e.a)
o=e.b
o.toString
o=new B.t(s,r.h3(0,o))
s=o}return new A.iC(a2,t,v,x,r,a1,m,g,f,s,d.xx$,d.gb4U())},
h(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=B.N(d,G.C,y.r)
if(m==null)m=G.B
x=o.r
w=o.aTD(1)
v=o.aTD(-1)
u=o.a.e
t=x==null?o.anm(m):o.a3a(x,m)
o.a.toString
s=w==null
r=s?n:new A.hRQ(o,w)
q=v==null
p=q?n:new A.hRR(o,v)
s=s?n:o.a3a(w,m)
q=q?n:o.a3a(v,m)
return o.b4T(!1,new L.a6(new A.hRS(o,m),n),u,s,o.gajn(),r,p,o.a.ch,new A.hRT(o),q,t)}}
A.bOy.prototype={
m(){var x=this,w=x.ao$
if(w!=null)w.a1(x.gcV())
x.ao$=null
x.R()},
bD(){this.bP()
this.bO()
this.cW()}}
A.dsX.prototype={}
A.Pd.prototype={
a7(){return"_Unit."+this.b}}
A.eHt.prototype={
h3(d,e){return this.e.h3(0,e)},
Dy(d,e){var x,w,v,u=this.c,t=this.d,s=A.liA(u,t,e),r=s.a,q=s.b,p=B.a([],y.H),o=A.liy(u,r,q)
if(o.hj(u))o=A.kIv(o,r,q)
u=this.e
x=t.a
t=t.b
for(;;){w=o.a
if(w<=x)v=w===x&&o.b>t
else v=!0
if(!(!v&&p.length<1000))break
p.push(new I.mO(w,u.h3(0,w),A.liz(d,o,r),null))
o=A.kIv(o,r,q)}return p},
I(d){var x=this
return"RawTimeScale("+x.c.I(0)+"\u2013"+x.d.I(0)+" \u2192 "+B.ax(x.a)+"\u2013"+B.ax(x.b)+")"}}
A.IZ.prototype={
gjj(){return(this.b-this.a)/Math.max(1,this.c-0.1+0.1)},
gNO(){return Math.abs(this.gjj()*0.9)},
gaCm(){return this.a+this.gjj()*0.05},
h3(d,e){var x=this
return x.gaCm()+x.gjj()*e+J.nv(x.gjj())*x.gNO()/2},
cfX(d){var x=this
if(x.gjj()===0)return 0
return(d-x.gaCm()-J.nv(x.gjj())*x.gNO()/2)/x.gjj()},
cfH(d){var x,w=this,v=w.c
if(v===0||w.gjj()===0)return null
x=C.i.am(w.cfX(d))
if(x<0||x>=v)return null
return Math.abs(w.h3(0,x)-d)<=Math.abs(w.gjj())/2?x:null},
Dy(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=B.a([],y.H)
for(x=n.c,w=n.f,v=w!=null,u=n.a,t=0;t<x;++t){s=n.gjj()
r=n.gjj()
q=J.nv(n.gjj())
p=n.gjj()
o=v&&t<w.length?w[t]:E.ck(t+1,E.bO(d.gaP()),null,null)
m.push(new I.mO(t,u+s*0.05+r*t+q*Math.abs(p*0.9)/2,o,null))}return m},
I(d){return"RawBandScale("+this.c+" bands, "+B.ax(this.a)+"\u2013"+B.ax(this.b)+")"}}
var z=a.updateTypes(["ex(dV)","~()","ex(aG)","x(x,hl)","U<mO>(U<mO>,n(q)?)"])
A.hJp.prototype={
$0(){},
$S:0}
A.hJB.prototype={
$0(){var x,w=this.a
if(!w.a7T$)return
x=w.a7T$=!1
if(!(w.X_$?w.xx$===C.fZ:x))w.NW()},
$S:0}
A.hJA.prototype={
$2(d,e){return e instanceof B.dO||e instanceof B.i3?this.a.$1(e.b):C.ao},
$S:26}
A.hJz.prototype={
$1(d){var x=this.a
if(!x.AG$)return
x.AG$=!1
x.NW()},
$S:47}
A.hJw.prototype={
$1(d){var x=this.a
return x.n(new A.hJr(x))},
$S:20}
A.hJr.prototype={
$0(){return this.a.X_$=!0},
$S:0}
A.hJy.prototype={
$1(d){if(!this.a.AG$)this.b.$2(d.gkl(),C.fZ)},
$S:59}
A.hJx.prototype={
$1(d){var x=this.a
x.n(new A.hJq(x))
if(x.xx$===C.fZ)x.NW()},
$S:19}
A.hJq.prototype={
$0(){return this.a.X_$=!1},
$S:0}
A.hJv.prototype={
$1(d){var x=d.c
if(x===C.fZ)return
this.b.$2(d.b,x)
x=this.a
x.AG$=x.gasZ()},
$S:69}
A.hJt.prototype={
$1(d){var x=this.a
x.AG$=!1
x.a7T$=!0
x=d.d
if(x==null)x=C.eR
this.b.$2(d.b,x)},
$S:48}
A.hJu.prototype={
$1(d){var x=this.a.xx$
if(x==null)x=C.eR
return this.b.$2(d.b,x)},
$S:39}
A.hJs.prototype={
$1(d){return this.a.$0()},
$S:46}
A.hRO.prototype={
$0(){return this.a.n(new A.hRN())},
$S:0}
A.hRN.prototype={
$0(){},
$S:0}
A.hRL.prototype={
$2(d,e){return Math.max(d,e.b.length)},
$S:z+3}
A.hRP.prototype={
$0(){var x=this.a,w=this.b
x.r=w
x.sQU(w==null?null:this.c)},
$S:0}
A.hRM.prototype={
$2(d,e){var x,w,v,u,t
if(e==null)x=d
else{x=B.a([],y.H)
for(w=d.length,v=0;v<d.length;d.length===w||(0,B.K)(d),++v){u=d[v]
t=u.a
x.push(new I.mO(t,u.b,e.$1(t),u.d))}}return x},
$S:z+4}
A.hRT.prototype={
$2(d,e){var x=this.a
return x.It(x.bL5(d),e)},
$S:606}
A.hRQ.prototype={
$0(){return this.a.Cb(this.b,null,!0)},
$S:0}
A.hRR.prototype={
$0(){return this.a.Cb(this.b,null,!0)},
$S:0}
A.hRS.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u/2
w=this.a
v=w.w=w.bov(new B.A(u,x),this.b)
return K.e9(w.a.dt(d,v),v.a)},
$S:66};(function aliases(){var x=A.bOy.prototype
x.bgQ=x.m})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=A.aWR.prototype,"gbtA","btB",0)
w(v,"gRk","bot",1)
x(A.bBI.prototype,"gajn","ajo",2)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.Z,[A.hB,A.hl,A.MB,A.iC,A.cI8,A.aWR])
v(B.f3,[A.cgp,A.Pd])
u(A.amn,B.k)
v(B.du,[A.hJp,A.hJB,A.hJr,A.hJq,A.hRO,A.hRN,A.hRP,A.hRQ,A.hRR])
v(B.dx,[A.hJA,A.hRL,A.hRM,A.hRT,A.hRS])
v(B.cV,[A.hJz,A.hJw,A.hJy,A.hJx,A.hJv,A.hJt,A.hJu,A.hJs])
u(A.bOy,B.l)
u(A.dsX,A.bOy)
u(A.bBI,A.dsX)
v(F.cgN,[A.eHt,A.IZ])
x(A.bOy,B.de)
w(A.dsX,A.aWR)})()
B.cr(b.typeUniverse,JSON.parse('{"amn":{"k":[],"b":[]},"bBI":{"l":["amn"]}}'))
B.jJ(b.typeUniverse,JSON.parse('{"aWR":1}'))
var y=(function rtii(){var x=B.I
return{D:x("ou"),I:x("dM"),e:x("p<hB>"),c:x("p<hl>"),H:x("p<mO>"),s:x("p<n>"),r:x("dI"),C:x("T"),g:x("aAR"),i:x("q"),F:x("d6<Z?>?"),X:x("Z?"),M:x("~()")}})();(function constants(){var x=a.makeConstList
D.IZ=new A.Pd(0,"second")
D.e_U=new B.B(D.IZ,1)
D.e_X=new B.B(D.IZ,5)
D.e_V=new B.B(D.IZ,15)
D.e_W=new B.B(D.IZ,30)
D.J_=new A.Pd(1,"minute")
D.e_Y=new B.B(D.J_,1)
D.e00=new B.B(D.J_,5)
D.e_Z=new B.B(D.J_,15)
D.e0_=new B.B(D.J_,30)
D.J0=new A.Pd(2,"hour")
D.e01=new B.B(D.J0,1)
D.e03=new B.B(D.J0,3)
D.e04=new B.B(D.J0,6)
D.e02=new B.B(D.J0,12)
D.a9u=new A.Pd(3,"day")
D.e05=new B.B(D.a9u,1)
D.e06=new B.B(D.a9u,2)
D.aUU=new A.Pd(4,"week")
D.e07=new B.B(D.aUU,1)
D.Wk=new A.Pd(5,"month")
D.e08=new B.B(D.Wk,1)
D.e09=new B.B(D.Wk,3)
D.e0a=new B.B(D.Wk,6)
D.Wl=new A.Pd(6,"year")
D.e0b=new B.B(D.Wl,1)
D.doW=x([D.e_U,D.e_X,D.e_V,D.e_W,D.e_Y,D.e00,D.e_Z,D.e0_,D.e01,D.e03,D.e04,D.e02,D.e05,D.e06,D.e07,D.e08,D.e09,D.e0a,D.e0b],B.I("p<+(Pd,x)>"))
D.az5=x([],y.c)
D.lA=new A.cgp(0,"linear")
D.o6=new A.cgp(2,"band")})()};
(a=>{a["U/m7MaUIpyg1xkLC1tSA0WTuwIE="]=a.current})($__dart_deferred_initializers__);