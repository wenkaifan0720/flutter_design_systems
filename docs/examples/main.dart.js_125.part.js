((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
oml(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.db([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
p9t(d,e,f){var x
A:{if(D.ce===d||D.oT===d){x=e-f
break A}if(D.uc===d){x=e-0.5857864376269049*f
break A}if(D.aeD===d||D.aeE===d){x=e
break A}if(D.aeF===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
nIV(d,e){var x,w=B.mN(d,e,0.3333333333333333)
w.toString
x=B.mN(d,e,0.6666666666666666)
x.toString
return new B.db([d,w,x,e])},
oj4(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.db([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
nI0(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.oj4(new A.mt3(),new A.mt4(),2)
case 5:return A.oj4(new A.mt5(),new A.mt6(),2)
case 1:return D.dVI
case 2:return B.a([A.nIV(C.ku,C.dl)],y.e)
case 3:return B.a([A.nIV(C.ku,G.Ak),A.nIV(G.Ak,C.dl)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cE(x)))
v=new A.mt7()
u=B.a([C.ku],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mN(s,p,0.3333333333333333)
o.toString
n=B.mN(s,p,0.6666666666666666)
n.toString
x.push(new B.db([s,o,n,p]))}return x}},
pgd(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aM(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.p((i+t)/2,(h+s)/2)
C.d.l2(f,w)
C.d.a2S(f,w,B.a([new B.db([p,new B.p(r,l),new B.p(i,h),g]),new B.db([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
omH(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eK(8,D.eJP,!1,y.S)
for(x=y.e,w=J.cz(d),v=0;v<6;++v){u=D.Vm[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.pgd(A.nI0(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.db([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
mxu(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Vm[x]===d?1:0)
return w},
nIU(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cz(d),w=J.cz(e),v=0;v<x.gag(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
ac9(d){var x,w,v
for(x=J.cz(d),w=0,v=1;v<x.gag(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.Vm[w]},
eAr(d){var x,w,v,u=A.ac9(d).a
for(x=J.cz(d),w=0;w<x.gag(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
t3(d,e,f,g,h){var x=null
return new A.mB(h,x,d,f,e?D.b0C:D.DO,x,x,x,0,g)},
Vf(d){var x,w,v,u=null
A:{if(d instanceof A.mB){x=d
break A}if(d instanceof B.cn){w=d.a
v=d.b
x=A.t3(v,!1,u,w,D.ce)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.t3(v,!1,u,w,D.oT)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.t3(v,!1,u,w,D.uc)
break A}if(d instanceof B.lD){w=d.a
x=A.t3(C.bq,!0,u,w,D.ce)
break A}x=u
break A}return x},
o64(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.nIU(d.gadq(),e.gadq(),f)
if(d.gatc()||e.gatc()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.nIU(d.azw(v),e.azw(v),f))
u=C.d.cM(w,new A.hab())
t=B.fv(d.a,e.a,f)
s=A.ac9(x)
r=A.ac9(w[0])
q=A.ac9(w[1])
p=A.ac9(w[2])
o=A.ac9(w[3])
n=B.qp(d.d,e.d,f)
n.toString
m=A.oml(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bq(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eAr(x)
if(u)w=null
j=B.p9(d.x,e.x,f)
i=B.bq(d.y,e.y,f)
i.toString
return new A.mB(s,new A.d_q(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fv(d.a,e.a,f)
t=A.ac9(x)
s=B.qp(d.d,e.d,f)
s.toString
r=A.oml(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bq(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eAr(x)
o=B.p9(d.x,e.x,f)
n=B.bq(d.y,e.y,f)
n.toString
return new A.mB(t,null,s,q,r,p,null,o,n,w)},
oR9(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bA(d[x],e[x]))return!1
return!0},
MJ:function MJ(d,e){this.a=d
this.b=e},
mt3:function mt3(){},
mt4:function mt4(){},
mt5:function mt5(){},
mt6:function mt6(){},
mt7:function mt7(){},
d_q:function d_q(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hak:function hak(){},
mB:function mB(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hag:function hag(){},
hab:function hab(){},
haf:function haf(){},
hac:function hac(d,e){this.a=d
this.b=e},
hae:function hae(d,e,f){this.a=d
this.b=e
this.c=f},
had:function had(d,e){this.a=d
this.b=e},
haa:function haa(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hah:function hah(){},
lR:function lR(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hai:function hai(d){this.a=d},
haj:function haj(){},
dWV:function dWV(){},
dWW:function dWW(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[293],A)
D=c[802]
E=c[556]
G=c[852]
H=c[317]
F=c[369]
A.MJ.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.d_q.prototype={
gavQ(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaU(d){return C.d.cM(this.gavQ(),new A.hak())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.d_q&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga7(d){var x=this
return B.aJ(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
m_(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aD(s,", ")+")"},
N(d){return this.m_()}}
A.mB.prototype={
gAF(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gadq(){var x=this.r
return x==null?A.mxu(this.b):x},
gatc(){if(this.w==null){var x=this.c
x=x==null?null:x.gaU(0)
x=x===!1}else x=!0
return x},
azw(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gavQ()[d]
if(w!=null)return A.mxu(w)
return this.gadq()},
gab3(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.ce){w=x.c
w=w==null?null:C.d.cM(w.gavQ(),new A.hag())
w=w!==!1}return w},
aEv(d,e){var x=this,w=x.x
return new A.mB(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.G:w).E(0,d),Math.max(x.y,e),x.a)},
qu(d){return this.aEv(d,0)},
geW(){var x=this.a.ghM()
return new B.K(x,x,x,x)},
Z(d){var x,w=this,v=w.a.Z(d),u=w.d.bp(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bp(0,d)
return new A.mB(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
aeR(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.DO
return new A.mB(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
b7(d){var x=null
return this.aeR(x,x,x,d,x)},
jp(d){var x=null
return this.aeR(d,x,x,x,x)},
aBz(d,e){return this.aeR(d,e,null,null,null)},
jL(d,e){var x=A.Vf(d)
if(x!=null)return A.o64(x,this,e)
return this.tA(d,e)},
jV(d,e){var x=A.Vf(d)
if(x!=null)return A.o64(this,x,e)
return this.tB(d,e)},
b6p(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a2(a4),a1=d.x,a2=a1==null?null:a1.a2(a4)
if(a2==null)a2=C.G
x=a3.av(-a5)
w=new A.haf()
v=new A.had(new A.hac(d,w),new A.hae(d,Math.max(x.gaH()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.E
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gatc()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.azw(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eK(4,d.gadq(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].t3(0,C.av)
o=g[1].t3(0,C.av)
f=g[2].t3(0,C.av)
e=B.rx(x,g[3].t3(0,C.av),f,a1,o).EP()
return new B.bD(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a_0(d,e,f){var x=this.b6p(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.rx(x.a,w[3],t,v,u)},
cjH(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.E()
e=B.a([],y.v)
x=new B.ad(a1.r,C.P,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.haa(a2,v,s,r)
p=q.$1(C.ku)
u=p.a
t=p.b
if(v===0){u=new B.bw(u,t)
e.push(u)
t=x.f
if(t!=null)u.bG(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.as(u,t)
e.push(u)
t=x.f
if(t!=null)u.bG(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.nI0(a1,s,r):A.omH(w,s,r)
else{n=a5[v]
o=A.eAr(n)==null?A.nI0(A.ac9(n),s,r):A.omH(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.F)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.ok(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bG(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.K(new B.df())
return x},
Bu(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gab3()){x=new B.ad($.E().r,C.P,null,null,B.a([],y.v))
x.K(new B.eI(p.a_0(d,e,f)))
return x}x=$.ozw()
B.nr(p)
w=x.a.get(p)
if(w==null){w=B.aA(y.z,y.i)
x.a1(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bD(new B.D(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gag(w)>=8)w.c_(0)
q=p.b6p(new B.z(0,0,0+v,0+t),e,f)
r=p.cjH(q.a,q.b,q.c)
w.a1(0,s,r)}return r.bL(new B.p(x,u))},
cz(d,e){return this.Bu(d,e,0)},
hT(d){return this.cz(d,null)},
h1(d,e){return this.Bu(d,e,this.a.ghM())},
ma(d){return this.h1(d,null)},
gpr(){return!0},
mk(d,e,f,g){if(this.gab3())d.ce(this.a_0(e,g,0),f)
else d.ab(this.Bu(e,g,0),f)},
vc(d,e,f){return this.mk(d,e,f,null)},
fw(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b0)return
x=t.b
if(x===0){if(u.gab3())d.ce(u.a_0(e,f,0),t.lh())
else d.ab(u.Bu(e,f,0),t.lh())
return}if(u.gab3()){x=u.a_0(e,f,-t.gvs())
w=u.a_0(e,f,t.ghM())
$.E()
v=B.G()
v.r=t.a.gt()
d.wQ(x,w,v)
return}d.ab(u.Bu(e,f,-(x*t.d)/2),t.lh())},
J(d,e){return this.fw(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.mB&&e.a.j(0,x.a)&&e.b===x.b&&J.H(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bA(e.r,x.r)&&A.oR9(e.w,x.w)&&J.H(e.x,x.x)&&e.y===x.y},
ga7(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.d5(v)
x=w.w
if(x==null)x=null
else x=B.d5(new B.qu(x,new A.hah(),B.aN(x).l("qu<1,a8?>")))
return B.aJ(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gAF())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.aD(t,", ")}t=u.c
v=t==null||t.gaU(0)?"":" "+t.m_()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.lR.prototype={
h9(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
bep(d,e){var x,w,v,u=this,t=null,s=d===E.be
if(s||d===E.b6)x=C.bq
else{x=u.h9(d)
x=B.fq(new B.ao(x,x))}w=s?D.b0C:D.DO
v=s?u.r:t
return new A.mB(u.a,t,x,v,w,u.w,t,t,0,e)},
DI(d){return this.bep(d,C.p)},
aAr(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.b6
x=d.b
if(x==null)x=E.b6
w=d.c
if(w==null)w=E.b6
v=d.d
if(v==null)v=E.b6
if(i===x&&x===w&&w===v)return k.bep(i,e)
u=new A.hai(k)
t=new A.haj()
s=C.d.k(B.a([i,x,w,v],y.U),E.be)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.mB(k.a,j,new H.iB(r,q,p,u),l,new B.db([o,n,m,t]),k.w,j,j,0,e)},
p0(d){return this.aAr(d,C.p)},
rR(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.lR(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Jv(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.lR(v,u,t,s,r,q,x.r,w)},
bfs(d){var x=null
return this.Jv(x,d,x,x,x,x)},
bfD(d){var x=null
return this.Jv(x,x,x,x,d,x)},
bfy(d){var x=null
return this.Jv(x,x,x,d,x,x)},
bfw(d){var x=null
return this.Jv(x,x,d,x,x,x)},
bfr(d){var x=null
return this.Jv(d,x,x,x,x,x)},
bfF(d){var x=null
return this.Jv(x,x,x,x,x,d)},
aeS(d,e,f,g,h){return this.Jv(d,e,f,g,h,null)},
a1t(d,e,f,g){return this.Jv(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.lR&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bA(e.w,w.w)
else x=!0
return x},
ga7(d){var x=this,w=x.w
if(w==null)w=null
else w=B.d5(w)
return B.aJ(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.dWV.prototype={}
A.dWW.prototype={}
var z=a.updateTypes(["y(MJ?)","ao(mj)","t(mj)"])
A.mt3.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:255}
A.mt4.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:255}
A.mt5.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:255}
A.mt6.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:255}
A.mt7.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cp(e*d)/e},
$S:15}
A.hak.prototype={
$1(d){return d==null},
$S:z+0}
A.hag.prototype={
$1(d){return d==null||d===D.ce},
$S:z+0}
A.hab.prototype={
$1(d){return A.eAr(d)==null},
$S:1673}
A.haf.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cz(d),w=0,v=0;v<6;++v){u=D.Vm[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.p9t(u,e,f)}return w},
$S:745}
A.hac.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:745}
A.hae.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fa(this.c.$3(d,x,e)),0))},
$S:1675}
A.had.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.F(g,0,1)
if(g===0)return w
x=this.b
x=B.a0Z(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1676}
A.haa.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aw(0,D.e2d[w].bp(0,d.a*x.c)).aw(0,D.dPD[w].bp(0,d.b*x.d))},
$S:323}
A.hah.prototype={
$1(d){return d},
$S:407}
A.hai.prototype={
$1(d){var x
if(d===E.b6||d===E.be)x=C.av
else{x=this.a.h9(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.haj.prototype={
$1(d){return d===E.be?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.MJ,B.h9)
v(B.dc,[A.mt3,A.mt4,A.mt5,A.mt6,A.hak,A.hag,A.hab,A.haf,A.hac,A.had,A.haa,A.hah,A.hai,A.haj])
v(B.dX,[A.mt7,A.hae])
v(B.a8,[A.dWW,A.dWV])
w(A.d_q,A.dWW)
w(A.mB,B.d4)
w(A.lR,A.dWV)
x(A.dWV,B.bx)
x(A.dWW,B.bx)})()
B.cF(b.typeUniverse,JSON.parse('{"mB":{"d4":[],"eW":[]}}'))
var y=(function rtii(){var x=B.L
return{_:x("pV"),b:x("o<U<t>>"),g:x("o<p>"),v:x("o<eA>"),K:x("o<ao>"),U:x("o<mj>"),e:x("o<+(p,p,p,p)>"),s:x("o<l>"),n:x("o<t>"),m:x("o<MJ?>"),H:x("U<t>"),i:x("jB"),z:x("+(D,nk?,t)"),S:x("+(p,p,p,p)"),Q:x("t8")}})();(function constants(){var x=a.makeConstList
D.uc=new A.MJ(2,"bevel")
D.ce=new A.MJ(0,"round")
D.DO=new B.db([0,0,0,0])
D.dPD=x([C.ku,C.dl,F.MF,F.of],y.g)
D.oT=new A.MJ(1,"continuous")
D.aeD=new A.MJ(3,"notch")
D.aeE=new A.MJ(4,"step")
D.aeF=new A.MJ(5,"concave")
D.Vm=x([D.ce,D.oT,D.uc,D.aeD,D.aeE,D.aeF],B.L("o<MJ>"))
D.elR=new B.p(0.72,0)
D.emj=new B.p(0.44,0)
D.aUs=new B.p(0.22,0.22)
D.eJF=new B.db([C.ku,D.elR,D.emj,D.aUs])
D.ekX=new B.p(0,0.44)
D.elg=new B.p(0,0.72)
D.eJH=new B.db([D.aUs,D.ekX,D.elg,C.dl])
D.dVI=x([D.eJF,D.eJH],y.e)
D.e2d=x([C.dl,F.MF,F.of,C.ku],y.g)
D.ub=new A.lR(D.ce,4,8,12,16,28,null,null)
D.b0C=new B.db([1,1,1,1])
D.eJP=new B.db([C.K,C.K,C.K,C.K])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pDB","ozw",()=>B.qv("RawCornerBorder paths"))})()};
(a=>{a["qNYGNNDNZPyD/nMbX2JSsQN5dc0="]=a.current})($__dart_deferred_initializers__);