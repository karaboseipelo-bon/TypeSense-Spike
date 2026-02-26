import Link from '@docusaurus/Link';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import Layout from '@theme/Layout';

function HomepageHeader() {
  const {siteConfig} = useDocusaurusContext();
  return (
    <header style={{padding: '4rem 0', textAlign: 'center'}}>
      <h1>{siteConfig.title}</h1>
      <p style={{fontSize: '1.25rem', maxWidth: '600px', margin: '0 auto'}}>
        {siteConfig.tagline}
      </p>
      <div style={{marginTop: '2rem'}}>
        <Link
          className="button button--primary button--lg"
          to="/docs/intro">
          Get Started
        </Link>
      </div>
    </header>
  );
}

export default function Home() {
  const {siteConfig} = useDocusaurusContext();
  return (
    <Layout title={siteConfig.title} description={siteConfig.tagline}>
      <main>
        <HomepageHeader />
      </main>
    </Layout>
  );
}
