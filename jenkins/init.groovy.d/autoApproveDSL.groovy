import jenkins.model.*
import org.jenkinsci.plugins.scriptsecurity.scripts.*

def scriptApproval = ScriptApproval.get()
scriptApproval.getPendingScripts().each { script ->
    scriptApproval.approveScript(script.hash)
}

println("All pending Job DSL scripts have been automatically approved.")
