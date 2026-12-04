((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,L,M,H,I,A={
lIv(d){var x,w,v,u,t,s,r
for(x=d.length,w=1/0,v=0;v<x;++v)for(u=d[v].b,t=u.length,s=1;s<t;++s){r=Math.abs(u[s].a-u[s-1].a)
if(r>0)w=Math.min(w,r)}return w},
lIw(d,e,f,g,h,i){var x,w,v,u,t=null
if(h!=null)return h.$1(d)
switch(f.a){case 0:return E.cm(d,E.bO(e.gaP()),t,t)
case 2:x=C.i.am(d)
return g!=null&&x>=0&&x<g.length?g[x]:E.cm(x+1,E.bO(e.gaP()),t,t)
case 1:w=new B.bI(B.LG(C.i.am(d),0,!1),0,!1)
if(i==1/0||i==-1/0)return e.iZ(w)
if(i>=31536e6){v=e.gaP()
u=e.gaP()
return E.lH(v.id,w,e.gbg(),u,e.gbh())}if(i>=24192e5)return e.n0(w)
if(i>=864e5)return e.iZ(w)
v=e.gaP()
u=e.gaP()
return E.lH(v.fy,w,e.gbg(),u,e.gbh())+e.grL()+e.b2T(new H.fz(B.fD(w),B.k0(w),B.SA(w)))}},
AI(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u){return new A.amJ(o,d,m,s,e,l,t,q,h,i,r,u,n,j,k,g,f,p,null)},
kQk(d){var x=d.r
x=x==null?null:x.length
return x==null?C.e.b2(d.c,0,new A.hU5()):x},
kQl(d){var x,w,v,u,t,s,r,q,p,o,n,m,l
for(x=d.c,w=x.length,v=1/0,u=-1/0,t=1/0,s=-1/0,r=0;r<w;++r)for(q=x[r].b,p=q.length,o=0;o<p;++o){n=q[o]
m=n.a
v=Math.min(v,m)
u=Math.max(u,m)
l=n.b
if(l==null)continue
t=Math.min(t,l)
s=Math.max(s,l)}if(d.f===D.o_){u=Math.max(0,A.kQk(d)-1)
v=0}if(v>u){v=0
u=1}if(t>s){t=0
s=1}l=F.biN(1,d.x,s,t,0,d.y)
return new A.cJh(v,u,l.c,l.d)},
hC:function hC(d,e){this.a=d
this.b=e},
hl:function hl(d,e){this.a=d
this.b=e},
chr:function chr(d,e){this.a=d
this.b=e},
MT:function MT(d,e){this.a=d
this.b=e},
iG:function iG(d,e,f,g,h,i,j,k,l,m,n,o){var _=this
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
amJ:function amJ(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v){var _=this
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
_.db=u
_.a=v},
cJh:function cJh(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aXt:function aXt(){},
hLG:function hLG(){},
hLS:function hLS(d){this.a=d},
hLR:function hLR(d){this.a=d},
hLQ:function hLQ(d){this.a=d},
hLN:function hLN(d){this.a=d},
hLI:function hLI(d){this.a=d},
hLP:function hLP(d,e){this.a=d
this.b=e},
hLO:function hLO(d){this.a=d},
hLH:function hLH(d){this.a=d},
hLM:function hLM(d,e){this.a=d
this.b=e},
hLK:function hLK(d,e){this.a=d
this.b=e},
hLL:function hLL(d,e){this.a=d
this.b=e},
hLJ:function hLJ(d){this.a=d},
bCu:function bCu(d,e,f,g,h,i,j,k){var _=this
_.d=$
_.e=d
_.w=_.r=_.f=null
_.Xl$=e
_.Xm$=f
_.AM$=g
_.a8s$=h
_.xC$=i
_.cf$=j
_.ao$=k
_.c=_.a=null},
hU8:function hU8(d){this.a=d},
hU7:function hU7(){},
hU5:function hU5(){},
hU9:function hU9(d,e,f){this.a=d
this.b=e
this.c=f},
hU6:function hU6(){},
hUd:function hUd(d){this.a=d},
hUa:function hUa(d,e){this.a=d
this.b=e},
hUb:function hUb(d,e){this.a=d
this.b=e},
hUc:function hUc(d,e){this.a=d
this.b=e},
bPj:function bPj(){},
dug:function dug(){},
kT1(d,e){var x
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
llh(d,e,f){var x,w
A:{if(D.IT===f){x=d.cfH(new H.fz(B.fD(e),B.k0(e),B.SA(e)),!0)
break A}if(D.IU===f||D.IV===f){x=d.b2T(new H.fz(B.fD(e),B.k0(e),B.SA(e)))
break A}if(D.a9s===f||D.aV1===f){x=d.gaP()
w=d.gaP()
w=E.lH(x.fy,e,d.gbg(),w,d.gbh())
x=w
break A}if(D.Wi===f){if(B.ah(e)===1){x=d.gaP()
w=d.gaP()
w=E.lH(x.id,e,d.gbg(),w,d.gbh())
x=w}else{x=d.gaP()
w=d.gaP()
w=E.lH(x.go,e,d.gbg(),w,d.gbh())
x=w}break A}if(D.Wj===f){x=d.gaP()
w=d.gaP()
w=E.lH(x.id,e,d.gbg(),w,d.gbh())
x=w
break A}x=null}return x},
lli(d,e,f){var x,w,v,u,t=(e.a-d.a)/Math.max(1,f)
for(x=0;x<19;++x){w=D.dpt[x]
v=w.a
u=w.b
if(A.kT1(v,u)>=t)return new B.B(v,u)}return new B.B(D.Wj,Math.max(1,C.i.am(F.jEN(0,t/A.kT1(D.Wj,1),1))))},
llg(d,e,f){var x
switch(e.a){case 0:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d),B.k0(d),B.SA(d)-C.q.ab(B.SA(d),f),0)
break
case 1:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d),B.k0(d)-C.q.ab(B.k0(d),f),0,0)
break
case 2:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d)-C.q.ab(B.fD(d),f),0,0,0)
break
case 3:x=B.W(B.ab(d),B.ah(d),B.aC(d)-C.q.ab(B.aC(d)-1,f),0,0,0,0)
break
case 4:x=B.W(B.ab(d),B.ah(d),B.aC(d)-(B.b8(d)-1),0,0,0,0)
break
case 5:x=B.W(B.ab(d),B.ah(d)-C.q.ab(B.ah(d)-1,f),1,0,0,0,0)
break
case 6:x=B.W(B.ab(d)-C.q.ab(B.ab(d),f),1,1,0,0,0,0)
break
default:x=null}return x},
kL0(d,e,f){var x
switch(e.a){case 0:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d),B.k0(d),B.SA(d)+f,0)
break
case 1:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d),B.k0(d)+f,0,0)
break
case 2:x=B.W(B.ab(d),B.ah(d),B.aC(d),B.fD(d)+f,0,0,0)
break
case 3:x=B.W(B.ab(d),B.ah(d),B.aC(d)+f,0,0,0,0)
break
case 4:x=B.W(B.ab(d),B.ah(d),B.aC(d)+7*f,0,0,0,0)
break
case 5:x=B.W(B.ab(d),B.ah(d)+f,1,0,0,0,0)
break
case 6:x=B.W(B.ab(d)+f,1,1,0,0,0,0)
break
default:x=null}return x},
Pt:function Pt(d,e){this.a=d
this.b=e},
eJi:function eJi(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h},
Jf:function Jf(d,e,f,g){var _=this
_.c=d
_.f=e
_.a=f
_.b=g}},D,F,E,K,G
J=c[1]
B=c[0]
C=c[2]
L=c[323]
M=c[565]
H=c[249]
I=c[252]
A=a.updateHolder(c[198],A)
D=c[509]
F=c[250]
E=c[310]
K=c[321]
G=c[330]
A.hC.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hC&&e.a===this.a&&e.b==this.b},
ga2(d){return B.aE(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
H(d){return"RawChartPoint("+B.au(this.a)+", "+B.au(this.b)+")"}}
A.hl.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.hl&&e.a===this.a&&B.bK(e.b,this.b)},
ga2(d){return B.aE(this.a,B.cC(this.b),C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
H(d){return"RawChartSeries("+this.a+", "+this.b.length+" points)"}}
A.chr.prototype={
a7(){return"RawChartXAxis."+this.b}}
A.MT.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.MT&&e.a===this.a&&e.b===this.b},
ga2(d){return B.aE(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
H(d){return"RawChartPointRef("+this.a+", "+this.b+")"}}
A.iG.prototype={
aw0(d){var x=this.w[d.a].b[d.b],w=this.d.h7(0,x.a),v=this.e,u=x.b
return new B.t(w,v.h7(0,u==null?v.c:u))}}
A.amJ.prototype={
p(){var x=null
return new A.bCu(D.az7,x,!1,!1,!1,x,x,x)},
dt(d,e){return this.d.$2(d,e)}}
A.cJh.prototype={}
A.aXt.prototype={
sRg(d){var x,w,v=d==null
if(this.xC$==null!==v){x=$.ax
w=this.gbv9()
if(v)x.an$.d.a.e.av(0,w)
else x.an$.d.a.e.D(0,w)}this.xC$=d},
bva(d){var x,w,v,u,t,s=this,r=null
if(!(d instanceof B.dN)||!d.b.i(0,C.hf)||s.xC$==null||s.c==null)return C.an
x=s.c
x.toString
w=B.ip(x,r,y.X)
x=y.F
v=y.g
while(w!=null){if(!w.gk7())return C.an
u=w.b
if(u==null)w=r
else{t=u.c
t.toString
t=B.a_(t,r,v)
w=x.a(t==null?r:t.Q)}}s.O8()
return C.aZ},
gHC(){var x=this.gac6()
if(x==null){x=this.Xl$
if(x==null){x=B.bT(!0,null,!0,!0,null,null,!1)
this.Xl$=x}}return x},
b7G(d){var x,w=this
if(d==w.gac6())return
x=d==null?w.Xl$:d
if(x!=null)x.a1(w.gRF())
w.gHC().ap(w.gRF())},
b1Y(){var x,w=this
w.sRg(null)
w.gHC().a1(w.gRF())
x=w.Xl$
if(x!=null)x.l()},
bpX(){var x=this
if(x.c==null)return
if(!x.gHC().gbw()&&x.gatK()&&x.xC$==null)x.O8()
else x.n(new A.hLG())},
gb61(){var x=B.ag(y.C)
if(this.gHC().gbw())x.D(0,C.u)
if(this.Xm$)x.D(0,C.X)
return x},
b60(d,e,f,g,h,i,j,k,l,m,n){var x,w,v=this,u=null,t=v.c
t.toString
t=B.N(t,G.C,y.r)
if(t==null)t=G.B
x=new A.hLS(v)
t=k==null?u:B.bU([new B.oB(t.ga70(),u,u),k],y.D,y.M)
w=v.gHC()
return B.G(u,u,u,B.dD(!1,u,K.EC(B.c8(B.cS(C.aA,new B.a2(!0,e,u),C.r,!0,u,u,x,u,new A.hLJ(x),new A.hLK(v,l),new A.hLL(v,l),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,new A.hLM(v,l),u,u,u,u,u,u,u,u),C.al,u,u,new A.hLN(v),new A.hLO(v),new A.hLP(v,l),!0),!1,u,!0,u,u,u,new A.hLQ(v),u,u),u,u,u,w,!0,u,u,u,new A.hLR(h),u,u),!0,u,u,t,m,u,!1,u,!1,u,u,u,u,u,u,u,u,g,u,u,u,f,u,u,u,u,u,u,u,u,u,u,u,u,j,u,u,u,u,u,i,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.m,n)}}
A.bCu.prototype={
gId(){var x,w=this,v=w.d
if(v===$){x=B.h2(null,1,w)
x.eB()
x.f2$.D(0,new A.hU8(w))
w.d!==$&&B.aK()
w.d=x
v=x}return v},
gac6(){return this.a.CW},
gatK(){return this.r!=null},
O8(){return this.ID(null,null)},
aF(){this.aL()
this.gHC().ap(this.gRF())},
aq(d){var x,w,v,u,t,s=this
s.au(d)
s.b7G(d.CW)
if(B.bK(d.c,s.a.c)){x=s.a
x=d.f===x.f&&d.x===x.x&&d.y===x.y}else x=!1
if(x)return
x=s.gId()
w=x.x
w===$&&B.m()
s.e=s.Sh(w,d)
s.f=s.aGx(w,d)
x.su(0)
w=s.c
w.toString
w=E.bM(w)
v=s.a
E.fi(x,1,new E.kt(w).n5(v.cy,v.db),M.bc,null)
u=s.r
if(u!=null){x=u.a
w=!1
if(x>=0){v=s.a.c
if(x<v.length){t=u.b
if(t>=0){x=v[x].b
x=t<x.length&&x[t].b!=null}else x=w}else x=w}else x=w
x=!x}else x=!1
if(x){s.r=null
s.sRg(null)
s.AM$=!1
s.a.toString}},
l(){this.gId().l()
this.b1Y()
this.bia()},
aGx(d,e){var x,w,v,u,t=A.kQl(e),s=this.f
if(s==null||d>=1)return t
x=B.b6(s.a,t.a,d)
x.toString
w=B.b6(s.b,t.b,d)
w.toString
v=B.b6(s.c,t.c,d)
v.toString
u=B.b6(s.d,t.d,d)
u.toString
return new A.cJh(x,w,v,u)},
Sh(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k
if(d>=1||this.e.length===0)return e.c
x=A.kQl(e)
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
k=B.b6(k,l.a,d)
k.toString
n=n?null:m.b
o=new A.hC(k,B.b6(n==null?w:n,o,d))}q.push(o)}v.push(new A.hl(r.a,q))}return v},
apQ(d,e){var x=this.a
return A.lIw(d,e,x.f,x.r,x.z,A.lIv(x.c))},
apR(d,e){var x=null,w=this.a.Q
w=w==null?x:w.$1(d)
if(w==null){w=this.a.as
w=w==null?x:w.qR(d,e)}return w==null?E.cm(d,E.bO(e.gaP()),x,x):w},
a3G(d,e){var x=this.a.c[d.a],w=x.b[d.b],v=this.apQ(w.a,e),u=w.b
u.toString
return e.a7_(v,x.a,this.apR(u,e))},
ao2(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=l.a,j=k.ax
if(j!=null)return j
x=B.ag(y.i)
for(k=k.c,w=k.length,v=1/0,u=-1/0,t=0;t<k.length;k.length===w||(0,B.K)(k),++t)for(s=k[t].b,r=s.length,q=0;q<s.length;s.length===r||(0,B.K)(s),++q){p=s[q]
o=p.b
if(o==null)continue
x.D(0,p.a)
v=Math.min(v,o)
u=Math.max(u,o)}k=y.s
n=B.a([d.aqL(l.a.c.length)],k)
if(x.a!==0){m=B.aM(x,x.$ti.c)
C.e.my(m)
C.e.E(n,B.a([d.aqK(m.length),d.Fp(l.apQ(C.e.gak(m),d),l.apQ(C.e.gb9(m),d)),d.W3(l.apR(v,d),l.apR(u,d))],k))}return C.e.aT(n,d.grL())},
Cf(d,e,f){var x,w=this,v=d==null
if(v)w.AM$=!1
x=J.y(d,w.r)
if(x&&e==w.xC$)return
w.n(new A.hU9(w,d,e))
if(x)return
w.a.toString
if(f&&!v){v=w.c
v.toString
x=B.N(v,G.C,y.r)
E.D4(v,w.a3G(d,x==null?G.B:x))}},
ID(d,e){return this.Cf(d,e,!1)},
bMT(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=this.w
if(g==null)return h
x=g.d
w=x instanceof A.Jf
v=w?x.chB(d.a):h
if(w&&v==null)return h
for(w=d.a,u=g.e,t=d.b,s=g.w,r=h,q=1/0,p=1/0,o=0;o<this.a.c.length;++o){n=s[o].b
for(m=0;m<n.length;++m){l=n[m]
k=l.b
if(k==null)continue
if(v!=null&&C.i.am(l.a)!==v)continue
j=Math.abs(x.h7(0,l.a)-w)
i=Math.abs(u.h7(0,k)-t)
if(!(j<q-0.5))l=j<=q+0.5&&i<p
else l=!0
if(l){r=new A.MT(o,m)
q=Math.min(j,q)
p=i}}}return r},
a_X(d,e){var x=d.a,w=this.a.c[x].b,v=d.b+e,u=w.length
for(;;){if(!(v>=0&&v<u))break
if(w[v].b!=null)return new A.MT(x,v)
v+=e}return null},
aeF(d,e){var x,w,v,u,t
for(x=d;w=this.a.c,x<w.length;++x){v=w[x].b.length
w=e?v:-1
u=e?-1:1
t=this.a_X(new A.MT(x,w),u)
if(t!=null)return t}return null},
aUC(d){var x,w,v,u,t=this,s=t.r,r=s==null,q=r?null:t.a_X(s,d)
if(q!=null)return q
if(r)x=d>0?-1:t.a.c.length
else x=s.a
w=x+d
r=d>0
for(;;){if(!(w>=0&&w<t.a.c.length))break
v=t.a.c[w].b.length
u=t.a_X(new A.MT(w,r?-1:v),d)
if(u!=null)return u
w+=d}return null},
bkF(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this.a.c,i=d.a,h=j[i].b[d.b],g=h.b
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
if(m){u=new A.MT(s,n)
t=l}}}return u},
ak0(d){var x,w,v=this,u=null,t=v.c.q(y.I).w,s=v.r
if(d.i(0,C.hf)){if(s==null)return C.an
v.ID(u,u)
return C.aZ}else if(d.i(0,C.cj)||d.i(0,C.cu)){x=d.i(0,C.cj)!==(t===C.I)?1:-1
if(s==null)w=v.aeF(0,x<0)
else{t=v.a_X(s,x)
w=t==null?s:t}}else if(d.i(0,C.c0)||d.i(0,C.by)){x=d.i(0,C.c0)?1:-1
if(s==null)w=v.aeF(0,!1)
else{t=v.bkF(s,x)
w=t==null?s:t}}else if(d.i(0,C.da)||d.i(0,C.dg)){t=s==null?u:s.a
if(t==null)t=0
w=v.aeF(t,d.i(0,C.dg))}else return C.an
if(w!=null)v.Cf(w,u,!0)
return C.aZ},
bpZ(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=null,a1=d.gId().x
a1===$&&B.m()
x=d.a
x.toString
w=d.aGx(a1,x)
v=d.c.q(y.I).w
u=v===C.I
t=d.a.w.Y(v).oG(new B.F(0,0,0+a2.a,0+a2.b))
x=t.d
s=t.b
r=new F.Jk(w.c,w.d,a0,x,s)
q=new A.hU6()
p=r.DE(a3,d.a.y)
o=d.a
n=o.Q
if(n!=null)m=q.$2(p,n)
else{o=o.as
o=o==null?a0:o.auF(p,a3)
m=o==null?p:o}o=t.c
n=t.a
l=d.a.at
l=l==null?a0:l.$1(m)
k=Math.min(o-n,Math.max(0,B.eM(l==null?0:l)))
if(k>0)t=u?new B.F(n,s,o-k,x):new B.F(n+k,s,o,x)
j=u?t.c:t.a
i=u?t.a:t.c
x=d.a
switch(x.f.a){case 0:s=new F.Jk(w.a,w.b,a0,j,i)
h=s
s=x
x=h
break
case 1:s=B.LG(C.i.am(w.a),0,!1)
o=B.LG(C.i.am(w.b),0,!1)
o=new A.eJi(new B.bI(s,0,!1),new B.bI(o,0,!1),new F.Jk(s,o,a0,j,i),j,i)
s=x
x=o
break
case 2:x=A.kQk(x)
s=d.a
x=new A.Jf(x,s.r,j,i)
break
default:s=x
x=a0}g=d.Sh(a1,s)
f=d.r
e=f==null?a0:g[f.a].b[f.b]
a1=q.$2(x.DE(a3,d.a.y),d.a.z)
if(e==null)s=a0
else{s=x.h7(0,e.a)
o=e.b
o.toString
o=new B.t(s,r.h7(0,o))
s=o}return new A.iG(a2,t,v,x,r,a1,m,g,f,s,d.xC$,d.gb61())},
h(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=B.N(d,G.C,y.r)
if(m==null)m=G.B
x=o.r
w=o.aUC(1)
v=o.aUC(-1)
u=o.a.e
t=x==null?o.ao2(m):o.a3G(x,m)
o.a.toString
s=w==null
r=s?n:new A.hUa(o,w)
q=v==null
p=q?n:new A.hUb(o,v)
s=s?n:o.a3G(w,m)
q=q?n:o.a3G(v,m)
return o.b60(!1,new L.a6(new A.hUc(o,m),n),u,s,o.gak_(),r,p,o.a.ch,new A.hUd(o),q,t)}}
A.bPj.prototype={
l(){var x=this,w=x.ao$
if(w!=null)w.a1(x.gcW())
x.ao$=null
x.R()},
bC(){this.bR()
this.bQ()
this.cX()}}
A.dug.prototype={}
A.Pt.prototype={
a7(){return"_Unit."+this.b}}
A.eJi.prototype={
h7(d,e){return this.e.h7(0,e)},
DE(d,e){var x,w,v,u=this.c,t=this.d,s=A.lli(u,t,e),r=s.a,q=s.b,p=B.a([],y.H),o=A.llg(u,r,q)
if(o.hm(u))o=A.kL0(o,r,q)
u=this.e
x=t.a
t=t.b
for(;;){w=o.a
if(w<=x)v=w===x&&o.b>t
else v=!0
if(!(!v&&p.length<1000))break
p.push(new I.mS(w,u.h7(0,w),A.llh(d,o,r),null))
o=A.kL0(o,r,q)}return p},
H(d){var x=this
return"RawTimeScale("+x.c.H(0)+"\u2013"+x.d.H(0)+" \u2192 "+B.au(x.a)+"\u2013"+B.au(x.b)+")"}}
A.Jf.prototype={
gjl(){return(this.b-this.a)/Math.max(1,this.c-0.1+0.1)},
gO_(){return Math.abs(this.gjl()*0.9)},
gaDf(){return this.a+this.gjl()*0.05},
h7(d,e){var x=this
return x.gaDf()+x.gjl()*e+J.nC(x.gjl())*x.gO_()/2},
chX(d){var x=this
if(x.gjl()===0)return 0
return(d-x.gaDf()-J.nC(x.gjl())*x.gO_()/2)/x.gjl()},
chB(d){var x,w=this,v=w.c
if(v===0||w.gjl()===0)return null
x=C.i.am(w.chX(d))
if(x<0||x>=v)return null
return Math.abs(w.h7(0,x)-d)<=Math.abs(w.gjl())/2?x:null},
DE(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=B.a([],y.H)
for(x=n.c,w=n.f,v=w!=null,u=n.a,t=0;t<x;++t){s=n.gjl()
r=n.gjl()
q=J.nC(n.gjl())
p=n.gjl()
o=v&&t<w.length?w[t]:E.cm(t+1,E.bO(d.gaP()),null,null)
m.push(new I.mS(t,u+s*0.05+r*t+q*Math.abs(p*0.9)/2,o,null))}return m},
H(d){return"RawBandScale("+this.c+" bands, "+B.au(this.a)+"\u2013"+B.au(this.b)+")"}}
var z=a.updateTypes(["ex(dT)","~()","ex(aI)","x(x,hl)","U<mS>(U<mS>,n(q)?)"])
A.hLG.prototype={
$0(){},
$S:0}
A.hLS.prototype={
$0(){var x,w=this.a
if(!w.a8s$)return
x=w.a8s$=!1
if(!(w.Xm$?w.xC$===C.fZ:x))w.O8()},
$S:0}
A.hLR.prototype={
$2(d,e){return e instanceof B.dN||e instanceof B.i5?this.a.$1(e.b):C.an},
$S:26}
A.hLQ.prototype={
$1(d){var x=this.a
if(!x.AM$)return
x.AM$=!1
x.O8()},
$S:47}
A.hLN.prototype={
$1(d){var x=this.a
return x.n(new A.hLI(x))},
$S:21}
A.hLI.prototype={
$0(){return this.a.Xm$=!0},
$S:0}
A.hLP.prototype={
$1(d){if(!this.a.AM$)this.b.$2(d.gkm(),C.fZ)},
$S:59}
A.hLO.prototype={
$1(d){var x=this.a
x.n(new A.hLH(x))
if(x.xC$===C.fZ)x.O8()},
$S:19}
A.hLH.prototype={
$0(){return this.a.Xm$=!1},
$S:0}
A.hLM.prototype={
$1(d){var x=d.c
if(x===C.fZ)return
this.b.$2(d.b,x)
x=this.a
x.AM$=x.gatK()},
$S:68}
A.hLK.prototype={
$1(d){var x=this.a
x.AM$=!1
x.a8s$=!0
x=d.d
if(x==null)x=C.eQ
this.b.$2(d.b,x)},
$S:48}
A.hLL.prototype={
$1(d){var x=this.a.xC$
if(x==null)x=C.eQ
return this.b.$2(d.b,x)},
$S:38}
A.hLJ.prototype={
$1(d){return this.a.$0()},
$S:46}
A.hU8.prototype={
$0(){return this.a.n(new A.hU7())},
$S:0}
A.hU7.prototype={
$0(){},
$S:0}
A.hU5.prototype={
$2(d,e){return Math.max(d,e.b.length)},
$S:z+3}
A.hU9.prototype={
$0(){var x=this.a,w=this.b
x.r=w
x.sRg(w==null?null:this.c)},
$S:0}
A.hU6.prototype={
$2(d,e){var x,w,v,u,t
if(e==null)x=d
else{x=B.a([],y.H)
for(w=d.length,v=0;v<d.length;d.length===w||(0,B.K)(d),++v){u=d[v]
t=u.a
x.push(new I.mS(t,u.b,e.$1(t),u.d))}}return x},
$S:z+4}
A.hUd.prototype={
$2(d,e){var x=this.a
return x.ID(x.bMT(d),e)},
$S:644}
A.hUa.prototype={
$0(){return this.a.Cf(this.b,null,!0)},
$S:0}
A.hUb.prototype={
$0(){return this.a.Cf(this.b,null,!0)},
$S:0}
A.hUc.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u/2
w=this.a
v=w.w=w.bpZ(new B.A(u,x),this.b)
return K.e8(w.a.dt(d,v),v.a)},
$S:67};(function aliases(){var x=A.bPj.prototype
x.bia=x.l})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u
var v
x(v=A.aXt.prototype,"gbv9","bva",0)
w(v,"gRF","bpX",1)
x(A.bCu.prototype,"gak_","ak0",2)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.X,[A.hC,A.hl,A.MT,A.iG,A.cJh,A.aXt])
v(B.f4,[A.chr,A.Pt])
u(A.amJ,B.k)
v(B.dp,[A.hLG,A.hLS,A.hLI,A.hLH,A.hU8,A.hU7,A.hU9,A.hUa,A.hUb])
v(B.dq,[A.hLR,A.hU5,A.hU6,A.hUd,A.hUc])
v(B.cU,[A.hLQ,A.hLN,A.hLP,A.hLO,A.hLM,A.hLK,A.hLL,A.hLJ])
u(A.bPj,B.l)
u(A.dug,A.bPj)
u(A.bCu,A.dug)
v(F.chT,[A.eJi,A.Jf])
x(A.bPj,B.de)
w(A.dug,A.aXt)})()
B.cl(b.typeUniverse,JSON.parse('{"amJ":{"k":[],"b":[]},"bCu":{"l":["amJ"]}}'))
B.jK(b.typeUniverse,JSON.parse('{"aXt":1}'))
var y=(function rtii(){var x=B.I
return{D:x("oB"),I:x("dJ"),e:x("p<hC>"),c:x("p<hl>"),H:x("p<mS>"),s:x("p<n>"),r:x("dH"),C:x("T"),g:x("aBe"),i:x("q"),F:x("d6<X?>?"),X:x("X?"),M:x("~()")}})();(function constants(){var x=a.makeConstList
D.IT=new A.Pt(0,"second")
D.e0j=new B.B(D.IT,1)
D.e0m=new B.B(D.IT,5)
D.e0k=new B.B(D.IT,15)
D.e0l=new B.B(D.IT,30)
D.IU=new A.Pt(1,"minute")
D.e0n=new B.B(D.IU,1)
D.e0q=new B.B(D.IU,5)
D.e0o=new B.B(D.IU,15)
D.e0p=new B.B(D.IU,30)
D.IV=new A.Pt(2,"hour")
D.e0r=new B.B(D.IV,1)
D.e0t=new B.B(D.IV,3)
D.e0u=new B.B(D.IV,6)
D.e0s=new B.B(D.IV,12)
D.a9s=new A.Pt(3,"day")
D.e0v=new B.B(D.a9s,1)
D.e0w=new B.B(D.a9s,2)
D.aV1=new A.Pt(4,"week")
D.e0x=new B.B(D.aV1,1)
D.Wi=new A.Pt(5,"month")
D.e0y=new B.B(D.Wi,1)
D.e0z=new B.B(D.Wi,3)
D.e0A=new B.B(D.Wi,6)
D.Wj=new A.Pt(6,"year")
D.e0B=new B.B(D.Wj,1)
D.dpt=x([D.e0j,D.e0m,D.e0k,D.e0l,D.e0n,D.e0q,D.e0o,D.e0p,D.e0r,D.e0t,D.e0u,D.e0s,D.e0v,D.e0w,D.e0x,D.e0y,D.e0z,D.e0A,D.e0B],B.I("p<+(Pt,x)>"))
D.az7=x([],y.c)
D.lv=new A.chr(0,"linear")
D.o_=new A.chr(2,"band")})()};
(a=>{a["f0C3YAOyuNhclDERgsP1ICWhUf0="]=a.current})($__dart_deferred_initializers__);