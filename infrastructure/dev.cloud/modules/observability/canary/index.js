const synthetics = require("Synthetics");
const log = require("SyntheticsLogger");

const check = async function () {
  const target = new URL(process.env.TARGET_URL);
  const requestOptions = {
    hostname: target.hostname,
    method: "GET",
    path: `${target.pathname}${target.search}`,
    port: 443,
    protocol: "https:",
  };
  await synthetics.executeHttpStep("public-url", requestOptions);
};

exports.handler = async () => {
  log.info("canary");
  return await check();
};
